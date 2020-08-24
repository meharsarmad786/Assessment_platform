class AddCommentsToAggregatedAnswers < ActiveRecord::Migration[6.0]
  def change
    add_column :aggregated_answers, :comments, :string, array: true
  end
end
