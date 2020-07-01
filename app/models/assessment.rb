class Assessment < ApplicationRecord
  belongs_to :organisation

  has_many :submissions
end
