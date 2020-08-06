class AddOptionsToQuestions < ActiveRecord::Migration[6.0]
  def change
    add_column :questions, :options, :string, array: true, default: nil
  end
end
