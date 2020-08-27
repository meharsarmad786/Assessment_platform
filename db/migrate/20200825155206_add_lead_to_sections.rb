class AddLeadToSections < ActiveRecord::Migration[6.0]
  def change
    add_column :sections, :lead, :string
    # Add a default 'lead' so we can set null to false
    Section.update_all(lead: 'Placeholder lead text')
    change_column_null :sections, :lead, false
  end
end
