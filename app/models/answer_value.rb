# Polymorphic base class for answer values
class AnswerValue < ApplicationRecord
  self.abstract_class = true

  has_one :answer, as: :answer_value
end
