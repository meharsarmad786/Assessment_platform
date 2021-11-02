class AddDueDateColumnToActionPlanItems < ActiveRecord::Migration[6.1]
  def change
    add_column :action_plan_items, :due_date, :datetime
  end
end
