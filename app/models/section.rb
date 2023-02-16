class Section < ApplicationRecord
  belongs_to :survey
  has_many :questions, dependent: :destroy
  has_many :answers, through: :questions

  # Title is displayed for in the dashboard & results
  validates :title, presence: true
  # Lead is displayed to the respondent
  validates :lead, presence: true

  validates :number, presence: true, numericality: { only_integer: true }
  validates_uniqueness_of :number, scope: :survey
  validates :duration, presence: true, numericality: true, allow_nil: true

  scope :employee, -> { joins(:survey).where(survey: { respondent_type: 'employee' }) }
  scope :representative, -> { joins(:survey).where(survey: { respondent_type: 'representative' }) }
  scope :student, -> { joins(:survey).where(survey: { respondent_type: 'student' }) }

  def copy_to(new_survey)
    new_section = self.dup
    new_section.survey = new_survey
    new_section
  end
end
