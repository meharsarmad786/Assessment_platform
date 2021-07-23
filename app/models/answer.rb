class Answer < ApplicationRecord
  belongs_to :submission
  belongs_to :question

  validates :question, uniqueness: { scope: :submission }

  # Answer value is where the actual response is stored.
  belongs_to :answer_value, polymorphic: true, dependent: :destroy, optional: true

  delegate :chosen_option, to: :answer_value
  
end
