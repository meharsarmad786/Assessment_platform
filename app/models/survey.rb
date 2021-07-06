class Survey < ApplicationRecord
  belongs_to :organisation_type
  belongs_to :respondent_type
  has_many :assessment_surveys, dependent: :destroy
  has_many :sections, dependent: :destroy

  validates :name, presence: true
end
