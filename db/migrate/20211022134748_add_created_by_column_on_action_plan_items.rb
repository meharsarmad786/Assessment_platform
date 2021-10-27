class AddCreatedByColumnOnActionPlanItems < ActiveRecord::Migration[6.1]
  def up
    add_reference :action_plan_items, :created_by, foreign_key: { to_table: :users }
    # populate the column for all existing Action Plan Items
    ActionPlanItem.find_each do |ap_item|
      ap_item.update!(created_by: ap_item.organisation.owner)
    end
    # Add a DB level constraint. Action plan items must have owners.
    change_column_null :action_plan_items, :created_by_id, false
  end

  def down
    remove_reference :action_plan_items, :created_by, foreign_key: true
  end
end
