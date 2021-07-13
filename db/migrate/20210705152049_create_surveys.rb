class CreateSurveys < ActiveRecord::Migration[6.1]
  def change
    create_table :surveys do |t|
      t.string :name
      t.boolean :draft, null: false, default: true
      t.integer :respondent_type, null: false
      t.integer :organisation_type, null: false

      t.timestamps
    end
  end
end
