class AddAllAssessmentSurveys < ActiveRecord::Migration[6.1]
  def change
    rep_business = MigrationSurvey.find_by(name: '2020 Business SA')
    emp_business = MigrationSurvey.find_by(name: '2020 Business EA')
    rep_edu = MigrationSurvey.find_by(name: '2020 Education SA')
    emp_edu = MigrationSurvey.find_by(name: '2020 Education EA')

    MigrationAssessment.all.each do |assessment|
      org = MigrationOrganisation.find_by(id: assessment.organisation_id)

      if org.present? && org.organisation_type == 0
        MigrationAssessmentSurvey.create!(survey: rep_business, assessment: assessment, respondent_type: rep_business.respondent_type)
        MigrationAssessmentSurvey.create!(survey: emp_business, assessment: assessment, respondent_type: emp_business.respondent_type)
      elsif org.present? && org.organisation_type == 1
        MigrationAssessmentSurvey.create!(survey: rep_edu, assessment: assessment, respondent_type: rep_edu.respondent_type)
        MigrationAssessmentSurvey.create!(survey: emp_edu, assessment: assessment, respondent_type: emp_edu.respondent_type)
      end
    end
  end
end

class MigrationSurvey < ActiveRecord::Base
  self.table_name = 'surveys'
  belongs_to :respondent_type, class_name: 'MigrationRespondentType'
  has_many :assessment_surveys, class_name: 'MigrationAssessmentSurvey', foreign_key: 'survey_id'
end

class MigrationRespondentType < ActiveRecord::Base
  self.table_name = 'respondent_types'
  has_many :surveys, class_name: 'MigrationSurvey', foreign_key: 'respondent_id'
end

class MigrationAssessment < ActiveRecord::Base
  self.table_name = 'assessments'
  has_many :assessment_surveys, class_name: 'MigrationAssessmentSurvey', foreign_key: 'assessment_id'
  belongs_to :organisation, class_name: 'MigrationOrganisation'
end

class MigrationOrganisation < ActiveRecord::Base
  self.table_name = 'organisations'
  has_many :assessments, class_name: 'MigrationAssessment'
end

class MigrationAssessmentSurvey < ActiveRecord::Base
  self.table_name = 'assessment_surveys'
  belongs_to :assessment, class_name: 'MigrationAssessment'
  belongs_to :survey, class_name: 'MigrationSurvey'
  belongs_to :respondent_type, class_name: 'MigrationRespondentType'
end

