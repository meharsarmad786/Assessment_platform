class Section < ApplicationRecord
  has_many :questions, dependent: :destroy
  enum survey: { employee: 0, representative: 1 }
end
