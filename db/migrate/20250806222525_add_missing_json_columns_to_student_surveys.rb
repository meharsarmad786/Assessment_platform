class AddMissingJsonColumnsToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    # Add missing JSON columns for student surveys
    add_column :student_surveys, :mental_health_conditions, :json
    add_column :student_surveys, :lived_care_types, :json
  end
end
