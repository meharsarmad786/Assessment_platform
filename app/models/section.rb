class Section < ApplicationRecord
  belongs_to :survey
  has_many :questions, dependent: :destroy
  has_many :answers, through: :questions

  # validates_uniqueness_of :number, scope: [:survey_enum, :org_type_enum]
end
