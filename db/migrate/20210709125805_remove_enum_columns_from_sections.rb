class RemoveEnumColumnsFromSections < ActiveRecord::Migration[6.1]
  def change
    remove_column :sections, :survey_enum, :integer
    remove_column :sections, :org_type_enum, :integer
  end
end
