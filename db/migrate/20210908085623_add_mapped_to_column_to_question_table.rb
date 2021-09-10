class AddMappedToColumnToQuestionTable < ActiveRecord::Migration[6.1]
  def change
    add_reference :questions, :mapped_to, foreign_key: { to_table: :questions }
  end
end
