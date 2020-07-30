class CreateTickAnswers < ActiveRecord::Migration[6.0]
  def change
    create_table :tick_answers do |t|
      t.references :answer, null: false, foreign_key: true
      t.jsonb :options

      t.timestamps
    end
  end
end
