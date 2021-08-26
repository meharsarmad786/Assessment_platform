class Recommendation < ApplicationRecord
  belongs_to :question
  
  validates :title, :body, :category, presence: true
end
