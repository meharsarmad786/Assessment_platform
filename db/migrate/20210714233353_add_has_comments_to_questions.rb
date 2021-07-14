class AddHasCommentsToQuestions < ActiveRecord::Migration[6.1]
  def change
    add_column :questions, :has_comments, :boolean, default: true, null: false
  end
end
