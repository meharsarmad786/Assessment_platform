class AddReverseScoreToQuestions < ActiveRecord::Migration[6.0]
  def change
    add_column :questions, :reverse_score, :boolean, default: false, null: false
  end
end
