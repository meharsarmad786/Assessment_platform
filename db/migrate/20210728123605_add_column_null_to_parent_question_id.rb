class AddColumnNullToParentQuestionId < ActiveRecord::Migration[6.1]
  def change
    change_column_null :questions, :parent_question_id, null: true
  end
end
