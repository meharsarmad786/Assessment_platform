class AddPaidColumnToAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :assessments, :paid, :boolean, default: false, null: false
  end
end
