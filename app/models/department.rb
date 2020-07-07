class Department < ApplicationRecord
  belongs_to :organisation, inverse_of: :locations

  validates :name, uniqueness: { scope: :organisation }
end
