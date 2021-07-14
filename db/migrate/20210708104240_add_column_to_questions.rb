class AddColumnToQuestions < ActiveRecord::Migration[6.1]
  def change
    add_column :questions, :required, :boolean, default: true, null: false
  end
end
