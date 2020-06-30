class AddAssessmentLaunchedToUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :assessment_launched, :bool
  end
end
