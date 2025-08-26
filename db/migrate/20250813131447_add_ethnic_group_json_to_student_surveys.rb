class AddEthnicGroupJsonToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :student_surveys, :ethnic_group_json, :json
  end
end
