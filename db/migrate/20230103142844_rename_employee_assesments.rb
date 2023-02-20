class RenameEmployeeAssesments < ActiveRecord::Migration[6.1]
  def change
    rename_table :employee_assessments, :staff_surveys
  end
end
