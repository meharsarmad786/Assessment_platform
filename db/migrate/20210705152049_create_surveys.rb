class CreateSurveys < ActiveRecord::Migration[6.1]
  def change
    create_table :surveys do |t|
      t.string :name
      t.boolean :live, null: false, default: false
      t.references :organisation_type, null: false, foreign_key: true
      t.references :respondent_type, null: false, foreign_key: true

      t.timestamps
    end
  end
end
