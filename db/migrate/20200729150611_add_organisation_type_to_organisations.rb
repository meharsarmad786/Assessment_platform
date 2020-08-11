class AddOrganisationTypeToOrganisations < ActiveRecord::Migration[6.0]
  def change
    add_column :organisations, :organisation_type, :integer
    Organisation.find_each do |org|
      if org.name.blank?
        # Just so any half-formed orgs can pass validation
        org.name = "Organisation"
      end
      org.organisation_type = :business
      org.save!
    end

    change_column_null :organisations, :organisation_type, false
  end
end
