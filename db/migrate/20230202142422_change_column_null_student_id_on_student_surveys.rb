class ChangeColumnNullStudentIdOnStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    change_column_null(:student_surveys, :student_id, true)
  end
end
