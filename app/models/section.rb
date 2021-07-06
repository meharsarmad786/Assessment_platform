class Section < ApplicationRecord
  belongs_to :survey
  has_many :questions, dependent: :destroy
  has_many :answers, through: :questions

  enum survey_enum: { employee: 0, representative: 1 }
  enum organisation_type: { business: 0, school: 1 }

  validates_uniqueness_of :number, scope: [:survey_enum, :organisation_type]
end
