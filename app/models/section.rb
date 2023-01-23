class Section < ApplicationRecord
  belongs_to :survey
  has_many :questions, dependent: :destroy
  has_many :answers, through: :questions

  # Title is displayed for admins and in the dashboard & results but not to respondents
  validates :title, presence: true
  # Lead is what is displayed to the respondent
  validates :lead, presence: true
  validates :number, presence: true, numericality: { only_integer: true }
  validates_uniqueness_of :number, scope: :survey
  validates :duration, presence: true, numericality: true, allow_nil: true

  scope :employee, -> { joins(:survey).where(survey: { respondent_type: 'employee' }) }
  scope :representative, -> { joins(:survey).where(survey: { respondent_type: 'representative' }) }
end
