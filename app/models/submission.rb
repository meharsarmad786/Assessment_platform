# TODO: Plz comment me!
class Submission < ApplicationRecord
  belongs_to :assessment
  belongs_to :result, polymorphic: true
  validates :result_type, inclusion: {in: ['SelfAssessment', 'EmployeeAssessment']}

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
      Section.representative.joins(:survey)
    when 'EmployeeAssessment'
      Section.employee.joins(:survey)
    end

    # Order them by number
    sections.where(survey: { id: assessment.surveys.pluck(:id), organisation_type: assessment.organisation_type })
      .order(number: :asc).find_each do |section|
        unless has_completed(section)
          return section
        end
      end
  end

  def has_completed(section)
    relevant_answers = answers.
      joins(question: :section).
      where(sections: { id: section })

    relevant_answers.count == section.questions.count
  end

  def is_completed?
    respondent_type = Survey.respondent_types[survey_type]
    organisation_type = Survey.organisation_types[assessment.organisation_type]

    total_questions = Question.
      joins(section: :survey).
      where(survey: { id: assessment.surveys.pluck(:id), respondent_type: respondent_type, organisation_type: organisation_type }).
      count

    total_questions == self.answers.count
  end
end
