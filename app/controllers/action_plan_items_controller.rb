class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!,
    :has_completed_assessments!

  def index
    @action_plan_items = @organisation.action_plan_items

    categories = @action_plan_items.group_by(&:category)
    @categories = summary_categories(categories)
    @upcoming_action_plan_items = @organisation.action_plan_items.upcoming.order_by_due_date
    @completed_action_plan_items = @organisation.action_plan_items.completed.order_by_due_date
  end

  def create
    if params[:recommendation_id]
      rec = Recommendation.find(params[:recommendation_id])
      ActionPlanItem.create_from_recommendation!(rec, @organisation, plan_item_params)
    else
      ActionPlanItem.create_custom!(@organisation, plan_item_params)
    end
  end

  def update
    @action_plan_item = ActionPlanItem.find(params[:id])

    if @action_plan_item.update(update_plan_item_params)
      if request.xhr?
        render json: { message: 'Updated' }, status: :ok
      else
        redirect_to action_plan_path, notice: 'Item updated'
      end
    elsif request.xhr?
      render json: { error: 'Was not updated' }, status: :bad_request
    else
      redirect_to action_plan_path, alert: 'Oops, something went wrong. Please try again'
    end

  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  end

  def destroy
    action_plan_item = @organisation.action_plan_items.find(params[:id])

    if action_plan_item.destroy
      flash[:notice] = 'Action plan item deleted.'
    else
      flash[:alert] = "Couldn't delete action plan item. #{action_plan_item.errors.full_messages.to_sentence}"
    end
    redirect_to action_plan_path
  end

  private

  def find_organisation!
    @organisation = current_user.owner_of || current_user.viewable_organisation

    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation '\
                      'in order to view the action plan.'
      redirect_to root_path
    end
  end

  def has_completed_assessments!
    has_assessments = @organisation.assessments
      .joins(:assessment_transitions)
      .where(assessment_transitions: { to_state: 'employee_assessment_processed' })
      .any?

    unless has_assessments
      flash[:alert] = 'You must complete the assessment in order to view the action plan.'
      redirect_to root_path
    end
  end

  def plan_item_params
    params.permit(:due_date, :severity, :notes, :title, :category)
  end

  def update_plan_item_params
    params.require(:action_plan_item).permit(:due_date, :severity, :notes, :title, :category, :completed)
  end

  def summary_categories(data)
    categories = ['collaboration', 'communication', 'education', 'practice_and_policy']
    summary_categories = []

    categories.map do |category|
      if data[category].present?
        completed_count = data[category].select(&:completed?).count
        total_count = data[category].count
        summary_categories << { name: category, total_count: total_count, completed_count: completed_count }
      else
        summary_categories << { name: category, total_count: 0, completed_count: 0 }
      end
    end

    summary_categories
  end
end
