class SelfAssessment < ApplicationRecord
  belongs_to :user
  has_many :answers, dependent: :destroy
  
  validates :gender_pay_gap, presence: true
  validates :female_led, :equal_leadership, :equal_management,
    inclusion: {in: [true, false]}

  def has_completed_section(section_number, answers)
    # TODO: Passing in answers is not necessary here.
    # We can get the answers by filtering this self-assessment's answers for
    # answers that belong to questions that belong to this section.
    current_section = Section.find_by(number: section_number)
    number_of_questions = current_section.questions.count
    number_of_answers = answers.to_hash.length
    number_of_answers == number_of_questions
  end

  def is_completed?
    total_questions = Question.
      joins(:section).
      where(sections: {survey: :representative}).
      count
    
    total_questions == self.answers.count
  end
end
