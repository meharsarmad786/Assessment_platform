class Survey < ApplicationRecord
  belongs_to :organisation_type
  belongs_to :respondent_type
  has_many :assessment_surveys

  validates :name, presence: true
end
