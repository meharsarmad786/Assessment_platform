class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!,
    :has_completed_assessments!

  def index
    @action_plan_items = @organisation.action_plan_items
  end

  def create
    rec = Recommendation.find(params[:recommendation_id])

    ActionPlanItem.create_from_recommendation!(rec, @organisation, plan_item_params)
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
    params.permit(:severity, :notes)
  end
end
