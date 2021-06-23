class AddUniqueIndexOnSubmissionAndQuestionToAnswers < ActiveRecord::Migration[6.0]
  def change
    add_index :answers, [:question_id, :submission_id], unique: true
  end
end
