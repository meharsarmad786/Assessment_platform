class AddParentQuestionNumnberToQuestion < ActiveRecord::Migration[6.1]
  def change
    add_column :questions, :parent_question_number, :integer
    add_column :questions, :has_child_question, :boolean, default: false
  end
end
