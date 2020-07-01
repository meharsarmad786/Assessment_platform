class Organisation < ApplicationRecord
  belongs_to :owner, class_name: 'User', inverse_of: :owner_of

  validates :name, :industry, :reason_for_signup, presence: true
  has_many :assessments
end
