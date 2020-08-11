class AddFlagIndicatorFieldsToQuestions < ActiveRecord::Migration[6.0]
  def change
    add_column :questions, :reverse_score, :boolean, default: false, null: false
    add_column :questions, :do_now, :boolean, default: false, null: false
    add_column :questions, :do_next, :boolean, default: false, null: false
  end
end
