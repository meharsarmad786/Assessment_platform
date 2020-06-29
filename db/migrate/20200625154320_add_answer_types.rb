# Spin out our answer values into their own delegated types. We might regret
# this level of abstraction but let's run with it for now.
class AddAnswerTypes < ActiveRecord::Migration[6.0]
  def up
    create_table :progress_values do |t|
      t.integer :chosen_option

      t.timestamps
    end

    create_table :likert_values do |t|
      t.integer :chosen_option

      t.timestamps
    end

    add_column :answers, :answer_value_type, :string

    # This is a foreign key but 'cos it's polymorphic there's no FK constraint.
    add_column :answers, :answer_value_id, :integer

    Answer.find_each do |answer|
      # Everything so far is a ProgressValue because they're all
      # self-assessments
      answer.update_column(:answer_value_type, 'ProgressValue')
      # Make one too
      old_value = answer.read_attribute_before_type_cast(:answer_value)
      value = ProgressValue.create!(chosen_option: old_value)
      # Associate it
      answer.update_column(:answer_value_id, value.id)
    end

    remove_column :answers, :answer_value
  end

  def down
    add_column :answers, :answer_value, :integer

    # Put answer values back on answers
    Answer.find_each do |answer|
      answer_value = ProgressValue.find(answer.answer_value_id)
      answer.update_column(:answer_value, ProgressValue.chosen_options[answer_value.chosen_option])
    end

    remove_column :answers, :answer_value_id

    drop_table :progress_values 

    drop_table :likert_values

    remove_column :answers, :answer_value_type
  end
end
