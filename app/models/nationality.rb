class Nationality < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :code, presence: true, uniqueness: true
  validates :sort_order, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:sort_order, :name) }

  def self.for_select
    active.ordered.pluck(:name, :name)
  end

  def self.search(query)
    where('name ILIKE ?', "%#{query}%").active.ordered
  end
end 