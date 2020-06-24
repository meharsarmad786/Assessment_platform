class SelfAssessment < ApplicationRecord
  belongs_to :user
  has_many :answers, dependent: :destroy

  def has_completed_section(section_number, answers)
    current_section = Section.find_by(number: section_number)
    number_of_questions = current_section.questions.count
    number_of_answers = answers.to_hash.length
    number_of_answers == number_of_questions
  end

  def is_completed?
    Question.count == self.answers.count
  end
end
