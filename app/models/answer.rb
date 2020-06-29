class Answer < ApplicationRecord
  belongs_to :submission
  belongs_to :question

  validates :question, uniqueness: { scope: :submission }

  validates :answer_value, presence: true
  validates :answer_value_type, presence: true, inclusion: {in: ['YesNoValue', 'LikertValue']}
end
