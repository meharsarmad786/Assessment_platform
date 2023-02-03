class AddAgeGroupToAggregatedAnswers < ActiveRecord::Migration[6.1]
  def change
    add_column :aggregated_answers, :age_group, :integer
  end
end
