class PopulateSurveyIdToSection < ActiveRecord::Migration[6.1]
  def change
    rep_business = MigrationSurvey.find_by(name: '2020 Business SA')
    emp_business = MigrationSurvey.find_by(name: '2020 Business EA')
    rep_edu = MigrationSurvey.find_by(name: '2020 Education SA')
    emp_edu = MigrationSurvey.find_by(name: '2020 Education EA')

    MigrationSection.all.each do |section|
    # enum survey: { employee: 0, representative: 1 }
    # enum organisation_type: { business: 0, school: 1 }

    # if section survey = representative && organisation_type == school
      if section.survey == 1 && section.organisation_type == 1
        section.update!(survey_id: rep_edu.id)
      # if section survey = emp && organisation_type == school
      elsif section.survey == 0 && section.organisation_type == 1
        section.update!(survey_id: emp_edu.id)
      # if section survey = representative && organisation_type == business
      elsif section.survey == 1 && section.organisation_type == 0
        section.update!(survey_id: rep_business.id)
      # if section survey = emp && organisation_type == business
      elsif section.survey == 0 && section.organisation_type == 0
        section.update!(survey_id: emp_business.id)
      end
    end
  end
end

class MigrationSurvey < ActiveRecord::Base
  self.table_name = 'surveys'
end

class MigrationSection < ActiveRecord::Base
  self.table_name = 'sections'
end

class MigrationOrganisation < ActiveRecord::Base
  self.table_name = 'organisations'
end
