class RespondentType < ApplicationRecord
  has_many :surveys, dependent: :destroy
  has_many :assessment_surveys, dependent: :destroy

  validates :name, presence: true
  validates :friendly_id, presence: true
end
