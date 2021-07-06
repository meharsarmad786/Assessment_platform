class AddRepAndOrgTypesToDb < ActiveRecord::Migration[6.1]
  def change
    MigrationOrganisationType.create!(name: 'Business', friendly_id: 'business')
    MigrationOrganisationType.create!(name: 'Education', friendly_id: 'education')
    MigrationRespondentTypes.create!(name: 'Representative', friendly_id: 'representative')
    MigrationRespondentTypes.create!(name: 'Employee', friendly_id: 'employee')
  end
end

class MigrationOrganisationType < ActiveRecord::Base
  self.table_name = 'organisation_types'
end

class MigrationRespondentTypes < ActiveRecord::Base
  self.table_name = 'respondent_types'
end

MigrationOrganisationType.reset_column_information
MigrationRespondentTypes.reset_column_information