class AddStudentSurveyStateToAssessment < ActiveRecord::Migration[6.1]
  def change
    add_column :assessments, :student_survey_state, :string
  end
end
