class AddHasLocationsToOrganisations < ActiveRecord::Migration[6.0]
  def change
    add_column :organisations, :has_locations, :bool, default: false
  end
end
