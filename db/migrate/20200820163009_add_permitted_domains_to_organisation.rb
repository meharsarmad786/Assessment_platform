class AddPermittedDomainsToOrganisation < ActiveRecord::Migration[6.0]
  def change
    add_column :organisations, :permitted_domains, :string
    Organisation.find_each do |org|
      org.permitted_domains = org.domain
      org.save!
    end
    change_column_null :organisations, :permitted_domains, false
  end
end
