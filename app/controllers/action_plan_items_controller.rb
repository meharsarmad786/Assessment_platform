class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!,
    :has_completed_assessments!

  def index
    # Reps and owners can only see the action plans they created
    if !current_user.owner_of && !current_user.viewable_organisation
      @action_plan_items = @organisation.action_plan_items.where(created_by: current_user)
      @categories = @organisation.action_plan_summary_categories(current_user)
    else
      @action_plan_items = @organisation.action_plan_items
      @categories = @organisation.action_plan_summary_categories
    end

    @upcoming_action_plan_items = @action_plan_items.upcoming.order_by_due_date
    @completed_action_plan_items = @action_plan_items.completed.order_by_due_date
    @active_tab = params[:active_tab]
  end

  def create
    @action_plan_item = if params[:action_plan_item][:recommendation_id]
      ActionPlanItem.create_from_recommendation!(
        @organisation,
        plan_item_params,
        current_user
      )
    else
      ActionPlanItem.create_custom!(
        @organisation,
        plan_item_params,
        current_user
      )
    end

    track_creating_action_plan(@action_plan_item)
  end

  def update
    @action_plan_item = if current_user.non_owner_rep?
      current_user.action_plan_items.find(params[:id])
    else
      @organisation.action_plan_items.find(params[:id])
    end

    if @action_plan_item.update(plan_item_params)
      track_state_change(@action_plan_item) if plan_item_params.keys.include?('completed')

      if request.xhr?
        render json: { message: 'Updated' }, status: :ok
      else
        redirect_to action_plan_path(active_tab: active_tab_number), notice: 'Item updated'
      end
    elsif request.xhr?
      render json: { error: 'Was not updated' }, status: :bad_request
    else
      redirect_to action_plan_path(active_tab: active_tab_number), alert: 'Oops, something went wrong. Please try again'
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

  def track_state_change(action_plan_item)
    return if current_admin

    completed = ActiveModel::Type::Boolean.new.cast(plan_item_params.dig(:completed))
    action_plan_item_state = completed ? 'Complete' : 'Incomplete'
    MixpanelTracker.track_action_plan_item_state(current_user, action_plan_item, action_plan_item_state, request.remote_ip)
  end

  def track_creating_action_plan(action_plan_item)
    return if current_admin

    properties = {
      user: current_user,
      action_plan_item: action_plan_item,
      item_type: action_plan_item.recommendation.present? ? 'Suggested' : 'Custom',
      item_source: action_plan_item.survey_type&.titleize || 'Custom',
      remote_ip: request.remote_ip
    }

    MixpanelTracker.track_add_action_plan_item(**properties)
  end

  def find_organisation!
    @organisation = current_user.organisation

    unless @organisation
      flash[:alert] = <<~MESSAGE.squish
        You must be signed in as the owner of an organisation
        or a representative of the organisation in order to
        view the action plan.
      MESSAGE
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
    params.require(:action_plan_item).permit(
      :recommendation_id, :due_date, :severity,
      :notes, :title, :category, :completed
    )
  end

  def summary_categories(data)
    categories = Recommendation.categories.keys
    summary_categories = []

    categories.map do |category|
      if data[category].present?
        completed_count = data[category].count(&:completed?)
        total_count = data[category].count
        summary_categories << { name: category, total_count: total_count, completed_count: completed_count }
      else
        summary_categories << { name: category, total_count: 0, completed_count: 0 }
      end
    end

    summary_categories
  end

  def active_tab_number
    return if params.dig(:action_plan_item, :completed).nil?

    params[:action_plan_item][:completed] == 'false' ? 1 : 0
  end
end
