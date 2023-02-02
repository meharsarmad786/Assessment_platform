# A Survey holds all the information about a set of sections and questions that
# we ask during an assessment. There are two surveys used in each assessment,
# one for reps and one for employees.
class Survey < ApplicationRecord
  has_many :assessment_surveys, dependent: :destroy
  has_many :sections, dependent: :destroy
  has_many :questions, through: :sections, dependent: :destroy
  has_one :active_survey, dependent: :destroy
  has_many :aggregated_answers, through: :questions

  # Gotcha: These need to match the survey_type on any model inheriting from Result
  #         See is_completed? in Submission.rb.
  enum respondent_type: { employee: 0, representative: 1, student: 2 }
  enum demographics_version: { v1: 0, v2: 1 }, _suffix: 'demographics'

  validates :name, :respondent_type, presence: true
  validates :demographics_version, presence: true,
    if: proc { |s| s.employee? }

  def activate!
    active_survey ||= build_active_survey
    active_survey.respondent_type = respondent_type
    active_survey.save
  end

  def likert_questions_enabled?
    case respondent_type
    when 'representative'
      false
    when 'employee'
      true
    when 'student'
      true
    else
      false
    end
  end

  def progress_questions_enabled?
    case respondent_type
    when 'representative'
      true
    when 'employee'
      false
    when 'student'
      false
    else
      false
    end
  end
end
