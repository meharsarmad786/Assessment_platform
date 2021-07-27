class Department < ApplicationRecord
  belongs_to :assessment

  validates :name, uniqueness: { scope: :assessment }
end
