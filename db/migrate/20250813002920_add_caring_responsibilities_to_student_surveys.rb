class AddCaringResponsibilitiesToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :student_surveys, :caring_responsibilities, :json
  end
end
