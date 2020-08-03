class AddMoreDemoDataToAggregatedAnswers < ActiveRecord::Migration[6.0]
  def change
    add_column :aggregated_answers, :sex, :integer
    add_column :aggregated_answers, :ethnic_group, :integer
    add_column :aggregated_answers, :sexuality, :integer
    add_column :aggregated_answers, :parental_status, :integer
    add_column :aggregated_answers, :disability, :integer
    add_column :aggregated_answers, :belief_in_equal_opportunities, :integer
  end
end
