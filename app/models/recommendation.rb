class Recommendation < ApplicationRecord
  belongs_to :question

  has_rich_text :body

  validates_presence_of :title, :body, :category, :position
  validates_uniqueness_of :position

  enum category: {
    collaboration: 0, communication: 1, education: 2, practice_and_policy: 3
  }
end
