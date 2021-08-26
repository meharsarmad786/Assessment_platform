class CreateRecommendations < ActiveRecord::Migration[6.1]
  def change
    create_table :recommendations do |t|
      t.references :question, null: false, foreign_key: true
      t.string :title
      t.text :body
      t.string :category

      t.timestamps
    end
  end
end
