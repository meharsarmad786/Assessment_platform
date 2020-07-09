class Location < ApplicationRecord
  belongs_to :organisation, inverse_of: :locations
  belongs_to :representative, class_name: 'User', inverse_of: :representative_for, optional: true

  validates :name, uniqueness: { scope: :organisation }, presence: true

  def has_temp_representative?
    temp_representative_name.present? && temp_representative_email.present?
  end
end
