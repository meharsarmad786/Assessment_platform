class AddSurveysToDb < ActiveRecord::Migration[6.1]
  def change
    business = 0
    education = 1
    employee = 0
    rep = 1

    MigrationSurvey.create!(name: '2020 Business SA', live: true, respondent_type: rep, organisation_type: business)
    MigrationSurvey.create!(name: '2020 Business EA', live: true, respondent_type: employee, organisation_type: business)
    MigrationSurvey.create!(name: '2020 Education SA', live: true, respondent_type: rep, organisation_type: education)
    MigrationSurvey.create!(name: '2020 Education EA', live: true, respondent_type: employee, organisation_type: education)
  end
end

class MigrationSurvey < ActiveRecord::Base
  self.table_name = 'surveys'
end

MigrationSurvey.reset_column_information
