class UpdateCurrentOrganisationsMembershipActiveDate < ActiveRecord::Migration[6.1]
  def change
    MigrationOrganisation.all.each do |org|
      org.update!(membership_active_from: org.created_at)
      org.update!(membership_active: false) if org.membership_active_from == Date.today - 1.year
    end
  end
end

class MigrationOrganisation < ActiveRecord::Base
  self.table_name = 'organisations'
end

MigrationOrganisation.reset_column_information