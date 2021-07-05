class RespondentType < ApplicationRecord
  has_many :surveys
  has_many :assessment_surveys

  validates :name, presence: true
  validates :friendly_id, presence: true
end
