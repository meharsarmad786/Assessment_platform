class RemoveOrganisationTypeFromOrganisations < ActiveRecord::Migration[6.1]
  def up
    remove_column :organisations, :organisation_type, :integer
  end

  def down
    add_column :organisations, :organisation_type, :integer
  end
end
