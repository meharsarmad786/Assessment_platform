class ActionPlanItemsController < ApplicationController
  before_action :authenticate_user!

  def index
    @action_plan_items = current_user.organisation.action_plan_items
  end
end
