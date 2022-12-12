class Section < ApplicationRecord
  belongs_to :survey
  has_many :questions, dependent: :destroy
  has_many :answers, through: :questions

  validates :title, presence: true
  validates :lead, presence: true
  validates :number, presence: true, numericality: { only_integer: true }
  validates_uniqueness_of :number, scope: :survey
  validates :duration, presence: true, numericality: true, allow_nil: true

  scope :employee, -> { joins(:survey).where(survey: { respondent_type: 'employee' }) }
  scope :representative, -> { joins(:survey).where(survey: { respondent_type: 'representative' }) }
  #TODO delete once business code is removed, but keep for now for tests
  scope :business, -> { joins(:survey).where(survey: { organisation_type: 'business' }) }
  scope :school, -> { joins(:survey).where(survey: { organisation_type: 'school' }) }
end
