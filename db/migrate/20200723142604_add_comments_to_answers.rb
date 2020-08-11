class AddCommentsToAnswers < ActiveRecord::Migration[6.0]
  def change
    add_column :answers, :comment, :text
  end
end
