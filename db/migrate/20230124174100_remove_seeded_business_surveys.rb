# These surveys were seeded during previous migrations and now are no longer needed
# because businesses were split off into a different codebase.
# Rather than edit existing migrations which can cause issues,
# this migration will clean them up so that we don't need to manully remove them from
# our local development databases. A rake task was already run to clean them up in staging and prod.
# We have already removed the organisation_type column so cannot find_by organisation_type: business
# but as they were seeded in migrations we can find_by name.
class RemoveSeededBusinessSurveys < ActiveRecord::Migration[6.1]
  def change
    business_representative_survey = MigrationSurvey.find_by(name: '2020 Business SA')
    if business_representative_survey.present?
      business_representative_survey_is_active = MigrationActiveSurvey.find_by(survey: business_representative_survey)

      business_representative_survey_is_active.destroy if business_representative_survey_is_active.present?

      business_representative_survey.destroy
    end

    business_employee_survey = MigrationSurvey.find_by(name: '2020 Business EA')
    if business_employee_survey.present?
      business_employee_survey_is_active = MigrationActiveSurvey.find_by(survey: business_employee_survey)

      business_employee_survey_is_active.destroy if business_employee_survey_is_active.present?

      business_employee_survey.destroy
    end
  end
end

class MigrationSurvey < ActiveRecord::Base
  self.table_name = 'surveys'
  has_many :assessment_surveys, class_name: 'MigrationAssessmentSurvey', foreign_key: 'survey_id'
end
MigrationSurvey.reset_column_information

class MigrationActiveSurvey < ActiveRecord::Base
  self.table_name = 'active_surveys'
  belongs_to :survey, class_name: 'MigrationSurvey'
end
MigrationActiveSurvey.reset_column_information
