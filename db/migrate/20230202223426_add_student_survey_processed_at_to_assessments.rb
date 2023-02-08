class AddStudentSurveyProcessedAtToAssessments < ActiveRecord::Migration[6.1]
  def change
    add_column :assessments, :student_survey_processed_at, :datetime
  end
end
