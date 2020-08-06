class AddReverseScoreToQuestions < ActiveRecord::Migration[6.0]
  def change
    add_column :questions, :reverse_score, :bool, default: false
  end
end
