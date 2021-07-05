class OrganisationType < ApplicationRecord
  has_many :surveys

  validates :name, presence: true
  validates :friendly_id, presence: true
end
