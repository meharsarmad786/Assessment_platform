class CreateActionPlanItems < ActiveRecord::Migration[6.1]
  def change
    create_table :action_plan_items do |t|

      t.string :title, null: false
      t.integer :category, null: false
      t.integer :severity, null: false
      t.text :notes

      t.references :organisation, null: false, foreign_key: true
      t.references :recommendation, foreign_key: true

      t.timestamps
    end
  end
end
