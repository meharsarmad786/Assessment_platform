class ActionPlanItem < ApplicationRecord
  belongs_to :organisation

  validates_presence_of :title, :description, :category

  enum category: Recommendation.categories
  enum severity: { low: 0, medium: 1, high: 2 }
end