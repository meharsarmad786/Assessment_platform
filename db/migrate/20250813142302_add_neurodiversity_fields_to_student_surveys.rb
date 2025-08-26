class AddNeurodiversityFieldsToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :student_surveys, :neurodiversity_experience, :integer
    add_column :student_surveys, :neurodiversity_conditions, :json
  end
end
