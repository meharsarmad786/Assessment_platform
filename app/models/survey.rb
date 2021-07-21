# A Survey holds all the information about a set of sections and questions that
# we ask during an assessment. There are two surveys used in each assessment,
# one for reps and one for employees.
class Survey < ApplicationRecord
  attribute :survey_type

  has_many :assessment_surveys, dependent: :destroy
  has_many :sections, dependent: :destroy

  enum respondent_type: { employee: 0, representative: 1 }
  enum organisation_type: { business: 0, school: 1 }

  validates :name, :survey_type, presence: true
  validates :survey_type, inclusion: { in: %w(business_sa business_ea school_sa school_ea),
    message: "%{value} is not a valid option" }

  before_save :assign_types

  private

  def assign_types
    case self.survey_type
    when 'business_sa'
      self.organisation_type = :business
      self.respondent_type = :representative
    when 'business_ea'
      self.organisation_type = :business
      self.respondent_type = :employee
    when 'school_sa'
      self.organisation_type = :school
      self.respondent_type = :representative
    when 'school_ea'
      self.organisation_type = :school
      self.respondent_type = :employee
    end
  end
end
