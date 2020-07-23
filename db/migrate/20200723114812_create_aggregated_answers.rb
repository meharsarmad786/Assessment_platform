class CreateAggregatedAnswers < ActiveRecord::Migration[6.0]
  def change
    create_table :aggregated_answers do |t|
      t.references :assessment, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.integer :answer_value_chosen_option
      t.integer :gender
      t.integer :religion
      t.integer :count
    end
  end
end
