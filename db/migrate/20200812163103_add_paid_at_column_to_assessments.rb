class AddPaidAtColumnToAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :assessments, :paid_at, :datetime
  end
end
