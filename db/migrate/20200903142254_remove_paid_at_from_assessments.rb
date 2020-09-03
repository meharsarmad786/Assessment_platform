class RemovePaidAtFromAssessments < ActiveRecord::Migration[6.0]
  def change
    remove_column :assessments, :paid_at
  end
end
