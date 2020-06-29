class Answer < ApplicationRecord
  belongs_to :submission
  belongs_to :question

  validates :question, uniqueness: { scope: :submission }

  # TODO: Polymorphic association plz
  validates :answer_value_id, presence: true
  validates :answer_value_type, presence: true, inclusion: {in: ['YesNoValue', 'LikertValue']}
end
