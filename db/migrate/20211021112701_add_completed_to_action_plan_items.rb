class AddCompletedToActionPlanItems < ActiveRecord::Migration[6.1]
  def change
    add_column :action_plan_items, :completed, :boolean, default: false
  end
end
