class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!,
    :has_completed_assessments!

  def index
    @action_plan_items = if current_user.owner_of || current_user.viewable_organisation
      @organisation.action_plan_items
    else
      @organisation.action_plan_items.where(created_by: current_user)
    end
  end

  def create
    if params[:recommendation_id]
      rec = Recommendation.find(params[:recommendation_id])
      ActionPlanItem.create_from_recommendation!(
        rec,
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
  end

  def update
    @action_plan_item = ActionPlanItem.find(params[:id])

    if @action_plan_item.update(update_plan_item_params)
      render json: { message: 'Updated' }, status: :ok
    else
      render json: { error: 'Was not updated' }, status: :bad_request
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
    params.permit(:due_date, :severity, :notes, :title, :category)
  end

  def update_plan_item_params
    params.require(:action_plan_item).permit(:due_date, :severity, :notes, :title, :category)
  end
end
