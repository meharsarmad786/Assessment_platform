class UpdateAllLocationAndDepartmentReferences < ActiveRecord::Migration[6.1]
  def change
    MigrationOrganisation.all.each do |org|
      assessment = org.assessments.first
      if assessment.present?
        if org.locations.present?
          org.locations.each do |lo|
            lo.update!(assessment_id: assessment.id)
          end
        end
        if org.departments.present?
          org.departments.each do |dept|
            dept.update!(assessment_id: assessment.id)
          end
        end
      end
    end
  end
end

class MigrationAssessment < ActiveRecord::Base
  self.table_name = 'assessments'
  belongs_to :organisation, class_name: 'MigrationOrganisation'
  has_many :locations, class_name: 'MigrationLocation', foreign_key: 'assessment_id'
  has_many :departments, class_name: 'MigrationDepartment', foreign_key: 'assessment_id'
end
MigrationAssessment.reset_column_information

class MigrationLocation < ActiveRecord::Base
  self.table_name = 'locations'
  belongs_to :organisation, class_name: 'MigrationOrganisation'
  belongs_to :assessment, class_name: 'MigrationAssessment'
end
MigrationLocation.reset_column_information

class MigrationDepartment < ActiveRecord::Base
  self.table_name = 'departments'
  belongs_to :organisation, class_name: 'MigrationOrganisation'
  belongs_to :assessment, class_name: 'MigrationAssessment'
end
MigrationDepartment.reset_column_information

class MigrationOrganisation < ActiveRecord::Base
  self.table_name = 'organisations'
  has_many :assessments, class_name: 'MigrationAssessment', foreign_key: 'organisation_id'
  has_many :locations, class_name: 'MigrationLocation', foreign_key: 'organisation_id'
  has_many :departments, class_name: 'MigrationDepartment', foreign_key: 'organisation_id'
end
MigrationOrganisation.reset_column_information
