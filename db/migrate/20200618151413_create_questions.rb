class CreateQuestions < ActiveRecord::Migration[6.0]
  def change
    create_table :questions do |t|
      t.string :title, null: false
      t.integer :number, null: false
      t.references :section, null: false, foreign_key: true
      t.integer :response_type, null: false
      t.text :help

      t.timestamps
    end
  end
end
