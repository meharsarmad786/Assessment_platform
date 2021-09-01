class AddNewDemographicsToEmployeeAssessmentsAndAggregatedAnswers < ActiveRecord::Migration[6.1]
  def change
    [:employee_assessments, :aggregated_answers].each do |table|
      add_column table, :additional_needs, :integer
      add_column table, :disability_declared, :integer
      add_column table, :identifies_disability_as, :integer
      add_column table, :age, :integer
      add_column table, :single_parent, :integer
      add_column table, :pregnancy, :integer
      add_column table, :socio_economic_status, :integer
    end
  end
end
