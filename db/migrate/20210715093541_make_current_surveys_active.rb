class MakeCurrentSurveysActive < ActiveRecord::Migration[6.1]
  def change
    business_employee = MigrationSurvey.find_by(respondent_type: 0, organisation_type: 0, draft: false)
    business_representative = MigrationSurvey.find_by(respondent_type: 1, organisation_type: 0, draft: false)
    school_employee = MigrationSurvey.find_by(respondent_type: 0, organisation_type: 1, draft: false)
    school_representative = MigrationSurvey.find_by(respondent_type: 1, organisation_type: 1, draft: false)

    surveys = [business_employee, business_representative, school_employee, school_representative]
    surveys.length == 4 && surveys.each do |survey|
      active_survey = MigrationActiveSurvey.find_or_initialize_by(
        survey: survey,
        respondent_type: survey.respondent_type,
        organisation_type: survey.organisation_type
      )
      active_survey.new_record? && active_survey.save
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
