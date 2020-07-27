class AddEthnicGroupToEmployeeAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :employee_assessments, :ethnic_group, :integer
  end
end
