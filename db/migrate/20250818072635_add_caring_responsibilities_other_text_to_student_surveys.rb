class AddCaringResponsibilitiesOtherTextToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :student_surveys, :caring_responsibilities_other_text, :string
  end
end
