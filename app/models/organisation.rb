class Organisation < ApplicationRecord
  belongs_to :owner, class_name: 'User', inverse_of: :owner_of

  has_many :assessments
end
