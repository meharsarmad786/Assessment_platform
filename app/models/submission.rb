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
      Section.representative
    when 'EmployeeAssessment'
      Section.employee
    end

    # Order them by number
    sections.where(organisation_type: assessment.organisation_type).order(number: :asc).find_each do |section|
      unless has_completed(section)
        return section
      end
    end
  end

  #checks whether all questions in the SECTION were answered
  def has_completed(section)
    #same as
    # relevant_answers = self.answers.
    relevant_answers = answers.
      joins(question: :section).
      #filtering based on REQUIRED QUESTIONS
      where(sections: {id: section}, questions: {required: true})

      #filtering based on ANSWERS
    relevant_answers.count == section.questions.required.count
  end

  #checks whether all questions in the SURVEY were answered
  def is_completed?
    total_questions = Question.
      joins(:section).
      where(sections: {survey: survey_type, organisation_type: assessment.organisation_type}).
      required.count
    
    total_questions == self.answers.joins(:question).
      where(questions: {required: true}).count
  end
end
