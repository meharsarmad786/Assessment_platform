class CreateAssessmentSurveys < ActiveRecord::Migration[6.1]
  def change
    create_table :assessment_surveys do |t|
      t.references :assessment, null: false, foreign_key: true
      t.references :survey, null: false, foreign_key: true
      t.references :respondent_type, null: false, foreign_key: true

      t.timestamps
    end
  end
end
