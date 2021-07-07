class Survey < ApplicationRecord
  has_many :assessment_surveys, dependent: :destroy
  has_many :sections, dependent: :destroy

  enum respondent_type: { employee: 0, representative: 1 }
  enum organisation_type: { business: 0, school: 1 }

  validates :name, presence: true
end
