# A Submission relates answers to a result (SelfAssessment, StaffSurvey, StudentSurvey) and an assessment.
# It also ties them to a location and/or a department (optionally as required).
# Once the respondent chooses to 'submit' their answers we update the submitted_at column.
class Submission < ApplicationRecord
  belongs_to :assessment
  belongs_to :result, polymorphic: true
  validates :result_type, inclusion: { in: ['SelfAssessment', 'StaffSurvey', 'StudentSurvey'] }

  has_many :answers, dependent: :destroy

  belongs_to :location, optional: true
  # Only for employee assessments, but not worth putting on the employee
  # assessment model, I think.
  belongs_to :department, optional: true

  delegate :survey_type, to: :result

  # Work out the first incomplete section. This is quite an expensive query,
  # don't use it too much.
  def first_incomplete_section
    sections = case result_type
    when 'SelfAssessment'
      Section.representative.where(survey: assessment.representative_survey)
    when 'StaffSurvey'
      Section.employee.where(survey: assessment.employee_survey)
    when 'StudentSurvey'
      Section.student.where(survey: assessment.student_survey)
    end
    # Order them by number
    sections.order(number: :asc).find_each do |section|
      unless has_completed(section)
        return section
      end
    end
  end

  # Checks whether all questions in the SECTION were answered
  def has_completed(section)
    # same as
    # relevant_answers = self.answers.
    relevant_answers = answers
      .joins(question: :section)
      # filtering based on REQUIRED QUESTIONS
      .where(sections: { id: section }, questions: { required: true })

    # filtering based on ANSWERS
    relevant_answers.count == section.questions.required.count
  end

  # checks whether all questions in the SURVEY were answered
  def is_completed?
    respondent_type = Survey.respondent_types[survey_type]

    total_questions = Question
      .joins(section: :survey)
      .where(survey: { id: assessment.surveys.pluck(:id), respondent_type: respondent_type })
      .required.count

    total_questions == answers.joins(:question)
      .where(questions: { required: true }).count
  end
end
