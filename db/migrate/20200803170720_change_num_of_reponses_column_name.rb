class ChangeNumOfReponsesColumnName < ActiveRecord::Migration[6.0]
  def change
    rename_column :aggregated_answers, :count, :num_of_responses
  end
end
