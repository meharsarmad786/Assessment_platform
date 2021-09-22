class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!

  def index
    @action_plan_items = @organisation.action_plan_items
  end

  def create
    rec = Recommendation.find(params[:recommendation_id])

    ActionPlanItem.create_from_recommendation!(rec, @organisation)
  end

  private

  def find_organisation!
    @organisation = current_user.organisation
  end
end
