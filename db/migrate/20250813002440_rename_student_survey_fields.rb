class RenameStudentSurveyFields < ActiveRecord::Migration[6.1]
  def change
    # Rename existing fields to match the new form field names
    rename_column :student_surveys, :neurodiversity_experience, :disability_experience
    rename_column :student_surveys, :neurodiversity_conditions, :disability_conditions
    
    # Add missing fields that don't exist yet
    add_column :student_surveys, :pronouns, :integer
  end
end
