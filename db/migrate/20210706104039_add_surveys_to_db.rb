class AddSurveysToDb < ActiveRecord::Migration[6.1]
  def change
    business = MigrationOrganisationType.find_by(friendly_id: 'business')
    education = MigrationOrganisationType.find_by(friendly_id: 'education')
    rep = MigrationRespondentType.find_by(friendly_id: 'representative')
    employee = MigrationRespondentType.find_by(friendly_id: 'employee')

    MigrationSurvey.create!(name: '2020 Business SA', live: true, respondent_type: rep, organisation_type: business)
    MigrationSurvey.create!(name: '2020 Business EA', live: true, respondent_type: employee, organisation_type: business)
    MigrationSurvey.create!(name: '2020 Education SA', live: true, respondent_type: rep, organisation_type: education)
    MigrationSurvey.create!(name: '2020 Education EA', live: true, respondent_type: employee, organisation_type: education)
  end
end

class MigrationSurvey < ActiveRecord::Base
  self.table_name = 'surveys'
  belongs_to :organisation_type, class_name: 'MigrationOrganisationType'
  belongs_to :respondent_type, class_name: 'MigrationRespondentType'
end

class MigrationOrganisationType < ActiveRecord::Base
  self.table_name = 'organisation_types'
  has_many :surveys, class_name: 'MigrationSurvey', foreign_key: 'organisation_id'
end

class MigrationRespondentType < ActiveRecord::Base
  self.table_name = 'respondent_types'
  has_many :surveys, class_name: 'MigrationSurvey', foreign_key: 'respondent_id'
end
MigrationRespondentType.reset_column_information