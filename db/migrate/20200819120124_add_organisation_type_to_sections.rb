class AddOrganisationTypeToSections < ActiveRecord::Migration[6.0]
  def change
    add_column :sections, :organisation_type, :integer
    Section.find_each do |section|
      section.update(organisation_type: 0)
    end
    change_column_null :sections, :organisation_type, false
    remove_index :sections, name: "index_sections_on_number_and_survey"
    add_index :sections, [:number, :organisation_type]
  end
end
