class Section < ApplicationRecord
  has_many :questions
  enum survey: { employee: 0, representative: 1 }
end
