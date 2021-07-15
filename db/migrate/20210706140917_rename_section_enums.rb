class RenameSectionEnums < ActiveRecord::Migration[6.1]
  def change
    rename_column :sections, :survey, :survey_enum
    rename_column :sections, :organisation_type, :org_type_enum
  end
end
