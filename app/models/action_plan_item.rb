class ActionPlanItem < ApplicationRecord
  belongs_to :organisation
  belongs_to :recommendation, optional: true

  validates_presence_of :title, :description, :category

  has_rich_text :description

  enum category: Recommendation.categories
  enum severity: { low: 0, medium: 1, high: 2 }

  def self.create_from_recommendation!(rec, org)
    ap_item_attributes = {
      title: rec.title,
      description: rec.body,
      category: rec.category,
      severity: severities[:medium],
      organisation: org,
      recommendation: rec
    }

    create!(ap_item_attributes)
  end
end
