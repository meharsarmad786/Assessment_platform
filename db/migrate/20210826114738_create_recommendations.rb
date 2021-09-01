class CreateRecommendations < ActiveRecord::Migration[6.1]
  def change
    create_table :recommendations do |t|
      t.references :question, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body, null: false
      t.integer :category, null: false
      t.integer :position, null: false

      t.timestamps
    end
  end
end
