class Section < ApplicationRecord
  belongs_to :survey
  has_many :questions, dependent: :destroy
  has_many :answers, through: :questions

# these enums are deprecated and will be removed soon
  enum survey_enum: { employee: 0, representative: 1 }
  enum org_type_enum: { business: 0, school: 1 }

  validates_uniqueness_of :number, scope: [:survey_enum, :org_type_enum]
  validates_uniqueness_of :number, scope: :survey

  scope :employee, -> { joins(:survey).where(survey: { respondent_type: 'employee' }) }
  scope :representative, -> { joins(:survey).where(survey: { respondent_type: 'representative' }) }
  scope :business, -> { joins(:survey).where(survey: { organisation_type: 'business' }) }
  scope :school, -> { joins(:survey).where(survey: { organisation_type: 'school' }) }
end
