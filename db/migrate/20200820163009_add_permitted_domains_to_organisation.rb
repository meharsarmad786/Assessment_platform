class AddPermittedDomainsToOrganisation < ActiveRecord::Migration[6.0]
  def change
    add_column :organisations, :permitted_domains, :string
    Organisation.find_each do |org|
      parsed_email = Mail::Address.new(org.owner.email)
      org.permitted_domains = parsed_email.domain
      org.save!
    end
    change_column_null :organisations, :permitted_domains, false
  end
end
