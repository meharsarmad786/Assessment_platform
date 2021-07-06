class UpdateSectionSurveyToSurveyEnum < ActiveRecord::Migration[6.1]
  def change
    rename_column :sections, :survey, :survey_enum
  end
end
