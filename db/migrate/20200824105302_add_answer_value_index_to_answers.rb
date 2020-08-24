class AddAnswerValueIndexToAnswers < ActiveRecord::Migration[6.0]
  def change
    add_index :answers, [:answer_value_id, :answer_value_type]
  end
end
