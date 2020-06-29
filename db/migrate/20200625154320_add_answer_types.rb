class AddAnswerTypes < ActiveRecord::Migration[6.0]
  def change
    create_table :yes_no_value do |t|
      t.integer :value

      t.timestamps
    end

    create_table :likert_value do |t|
      t.integer :value

      t.timestamps
    end

    add_column :answers, :answer_value_type, :string
  end
end
