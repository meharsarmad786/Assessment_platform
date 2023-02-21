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
  enum respondent_type: RespondentType.to_enum

  validates :name, :respondent_type, presence: true

  def activate!
    active_survey ||= build_active_survey
    active_survey.respondent_type = respondent_type
    active_survey.save
  end

  def survey_editor
    SurveyEditor.new(self)
  end

  def copy!
    new_survey = dup
    new_survey.name = name + ' - (COPY)'
    new_survey.draft = true
    new_survey
  end
end
