class Department < ApplicationRecord
  belongs_to :assessment
  has_many :aggregated_answers, dependent: :destroy
  has_many :submissions, dependent: :destroy

  validates :name, uniqueness: { scope: :assessment }
end
