class CreateAggregatedAnswers < ActiveRecord::Migration[6.0]
  def up
    # Remove all the assessments, to ensure that the reports work for all
    # future assessmentsassessments
    Assessment.all.destroy_all

    create_table :aggregated_answers do |t|
      t.references :assessment, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.integer :answer_value_chosen_option
      t.integer :gender
      t.integer :religion
      t.integer :count
    end
  end

  def down
    drop_table :aggregated_answers
  end
end
