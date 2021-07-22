# A Survey holds all the information about a set of sections and questions that
# we ask during an assessment. There are two surveys used in each assessment,
# one for reps and one for employees.
class Survey < ApplicationRecord

  has_many :assessment_surveys, dependent: :destroy
  has_many :sections, dependent: :destroy

  enum respondent_type: { employee: 0, representative: 1 }
  enum organisation_type: { business: 0, school: 1 }

  validates :name, :respondent_type, :organisation_type, presence: true
  validates :respondent_type, inclusion: { in: %w(representative employee),
    message: "%{value} is not a valid option" }
  validates :organisation_type, inclusion: { in: %w(business school),
    message: "%{value} is not a valid option" }
end
