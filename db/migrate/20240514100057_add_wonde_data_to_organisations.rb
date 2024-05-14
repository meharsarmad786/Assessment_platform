class AddWondeDataToOrganisations < ActiveRecord::Migration[6.1]
  def change
    add_column :organisations, :wonde_id, :bigint, unique: true, default: nil
    add_column :organisations, :wonde_enabled, :boolean, default: false
    add_column :organisations, :postcode, :string, default: nil
  end
end
