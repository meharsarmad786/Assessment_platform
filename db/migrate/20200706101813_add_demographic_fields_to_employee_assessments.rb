class AddDemographicFieldsToEmployeeAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :employee_assessments, :sex, :integer
    add_column :employee_assessments, :gender, :integer
    add_column :employee_assessments, :sexuality, :integer
    add_column :employee_assessments, :religion, :integer
    add_column :employee_assessments, :parental_status, :integer
    add_column :employee_assessments, :disability, :integer
    add_column :employee_assessments, :belief_in_equal_opportunities, :integer
  end
end
