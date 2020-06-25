class Section < ApplicationRecord
  has_many :questions, dependent: :destroy
  enum survey: { employee: 0, representative: 1 }

  validates_uniqueness_of :number, scope: :survey
end
