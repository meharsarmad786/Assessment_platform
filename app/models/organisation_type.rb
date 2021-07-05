class OrganisationType < ApplicationRecord
  validates :name, presence: true
  validates :friendly_id, presence: true
end
