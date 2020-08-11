class MakeAggregatedAnswerValueJsonb < ActiveRecord::Migration[6.0]
  def change
    change_column :aggregated_answers, :answer_value_chosen_option, :jsonb, using: "(answer_value_chosen_option::varchar)::jsonb"
  end
end
