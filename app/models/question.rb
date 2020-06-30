class Question < ApplicationRecord
  belongs_to :section
  has_many :answers, dependent: :destroy
  enum response_type: { likert: 0, boolean: 1, tick: 2 }
end
