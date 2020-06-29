class Submission < ApplicationRecord
  belongs_to :assessment, polymorphic: true
  has_many :answers, dependent: :destroy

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
