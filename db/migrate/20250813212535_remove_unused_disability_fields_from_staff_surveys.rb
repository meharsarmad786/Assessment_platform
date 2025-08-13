class RemoveUnusedDisabilityFieldsFromStaffSurveys < ActiveRecord::Migration[6.1]
  def change
    remove_column :staff_surveys, :disability_experience, :integer
  end
end
