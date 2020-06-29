class Answer < ApplicationRecord
  belongs_to :submission
  belongs_to :question
  enum answer_value: { yes: 0, in_progress: 1, no: 2, dont_know: 3 }

  validates :question, uniqueness: { scope: :submission }

  validates :answer_value, presence: true
  validates :answer_value_type, presence: true, inclusion: {in: ['yes_no', 'likert']}
end
