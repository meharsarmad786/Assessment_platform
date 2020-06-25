class SelfAssessment < ApplicationRecord
  belongs_to :user
  has_many :answers, dependent: :destroy
  
  validates :gender_pay_gap, presence: true
  validates :female_led, :equal_leadership, :equal_management,
    inclusion: {in: [true, false]}

  def has_completed(section)
    relevant_answers = answers.
      joins(question: :section).
      where(sections: {id: section})

    relevant_answers.count == section.questions.count
  end

  def is_completed?
    total_questions = Question.
      joins(:section).
      where(sections: {survey: :representative}).
      count
    
    total_questions == self.answers.count
  end
end
