class RemoveGenderPayGapFromAssessments < ActiveRecord::Migration[6.1]
  def change
    remove_column :assessments, :gender_pay_gap, :integer
  end
end
