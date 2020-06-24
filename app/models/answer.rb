class Answer < ApplicationRecord
  belongs_to :self_assessment
  belongs_to :question
  enum answer_value: { 'Yes': 0, 'In progress': 1, 'No': 2, "Don't know": 3}

  validates :question, uniqueness: { scope: :self_assessment }
end
