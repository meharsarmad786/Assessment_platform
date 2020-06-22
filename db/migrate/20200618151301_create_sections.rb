class CreateSections < ActiveRecord::Migration[6.0]
  def change
    create_table :sections do |t|
      t.integer :duration, null: false
      t.integer :number, null: false, index: { unique: true }
      t.integer :survey, null: false
      t.text :title, null: false

      t.timestamps
    end
  end
end
