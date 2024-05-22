class AddLocalAuthorityCodeToOrganisations < ActiveRecord::Migration[6.1]
  def change
    add_column :organisations, :local_authority_code, :string, default: nil
  end
end
