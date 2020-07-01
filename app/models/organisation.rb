class Organisation < ApplicationRecord
  belongs_to :owner, class_name: 'User', inverse_of: :owner_of

  validates :name, :industry, :reason_for_signup, presence: true

  # For friendly landing pages. By putting the ID at the start, it'll always
  # get converted to just an ID when looking up by ID.
  def to_param
    "#{id}-#{name.parameterize}"
  end

end
