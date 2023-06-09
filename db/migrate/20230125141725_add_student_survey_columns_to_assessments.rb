class AddStudentSurveyColumnsToAssessments < ActiveRecord::Migration[6.1]
  def change
    add_column :assessments, :student_survey_launched_at, :datetime
    add_column :assessments, :student_survey_closed_at, :datetime
  end
end
