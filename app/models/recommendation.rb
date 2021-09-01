class Recommendation < ApplicationRecord
  belongs_to :question
  
  validates :title, :body, :category, presence: true

  enum category: {
    collaboration: 0, communication: 1, education: 2, practice_and_policy: 3
  }
end
