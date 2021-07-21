class CreateActiveSurveys < ActiveRecord::Migration[6.1]
  def change
    create_table :active_surveys do |t|
      t.references :survey, null: false, foreign_key: true
      t.integer :respondent_type, null: false
      t.integer :organisation_type, null: false

      t.timestamps
    end
  end
end
