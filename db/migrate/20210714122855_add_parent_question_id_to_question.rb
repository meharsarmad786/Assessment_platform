class AddParentQuestionIdToQuestion < ActiveRecord::Migration[6.1]
  def change
    add_column :questions, :parent_question_id, :integer
  end
end
