class OrganisationType < ApplicationRecord
  has_many :surveys, dependent: :destroy

  validates :name, presence: true
  validates :friendly_id, presence: true
end
