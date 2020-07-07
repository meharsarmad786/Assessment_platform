class RemoveAssessmentLaunchedFromUsers < ActiveRecord::Migration[6.0]
  def change
    remove_column :users, :assessment_launched, :boolean
    add_column :assessments, :launched, :boolean, default: false
  end
end
