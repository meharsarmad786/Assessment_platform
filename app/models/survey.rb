class Survey < ApplicationRecord
  has_many :assessment_surveys, dependent: :destroy
  has_many :sections, dependent: :destroy

  validates :name, presence: true
end
