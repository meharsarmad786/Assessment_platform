class Location < ApplicationRecord
  belongs_to :organisation, inverse_of: :locations
  belongs_to :representative, class_name: 'User', inverse_of: :representative_for, optional: true

  validates :name, uniqueness: { scope: :organisation }, presence: true
end
