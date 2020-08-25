class AddLocationAndDepartmentColumnsToAggregatedAnswers < ActiveRecord::Migration[6.0]
  def change
    add_reference :aggregated_answers, :location, foreign_key: true
    add_reference :aggregated_answers, :department, foreign_key: true
  end
end
