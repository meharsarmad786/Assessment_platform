class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!

  def index
    @action_plan_items = @organisation.action_plan_items
  end

  def create
    rec = Recommendation.find(params[:recommendation_id])
    ap_item_attributes = {
      title: rec.title,
      description: 'This is where the description would be.',
      category: rec.category,
      severity: ActionPlanItem.severities[:medium],
      organisation_id: @organisation.id
    }
    ActionPlanItem.create!(ap_item_attributes)
  end

  private

  def find_organisation!
    @organisation = current_user.organisation
  end
end
