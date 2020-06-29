class AddAnswerTypes < ActiveRecord::Migration[6.0]
  def change
    create_table :yes_no_values do |t|
      t.integer :value

      t.timestamps
    end

    create_table :likert_values do |t|
      t.integer :value

      t.timestamps
    end

    add_column :answers, :answer_value_type, :string

    reversible do |dir|
      dir.up do
        Answer.find_each do |answer|
          answer.update!(answer_value_type: 'YesNoValue')
        end
      end
    end
  end
end
