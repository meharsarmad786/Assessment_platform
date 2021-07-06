class UpdateSurveyIdOnSectionToBeForeignKey < ActiveRecord::Migration[6.1]
  def change
    add_foreign_key :sections, :surveys, column: :survey_id
    change_column_null(:sections, :survey_id, false)
  end
end
