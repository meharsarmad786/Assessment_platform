# Countries are associated with locations and/or assessments where they are
# used to:
#
# a) Represent where the location/assessment is being taken.
# b) Hide certain questions about employee demographics where there is a
#    legal requirement to do so. For example in Germany it's illegal to
#    ask employees certain questions about themselves. These questions are
#    then automatically set to 'Prefer not to say' when submitting.
class Country < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validate :hidden_demographics_are_valid
  # Position is optional because we default to alphabetical.
  validates :position, uniqueness: true, allow_nil: true

  # Use restrict_with_error so that if an admin tries to delete a country that
  # has associated data, they'll be prevented from doing so.
  has_many :locations, inverse_of: :country, dependent: :restrict_with_error
  has_many :assessments, inverse_of: :country, dependent: :restrict_with_error

  default_scope { order(position: :asc, name: :asc) }

  # Public: Convert the array of hidden demographics into a friendly string
  # to show in the admin panel / when editing countries.
  #
  # They're not _super_ friendly because they have underscores in, but it's
  # better than nothing.
  def hidden_demographics_str
    hidden_demographics.join(', ')
  end

  private

  # Internal: Ensure all hidden demographics are real demographics.
  def hidden_demographics_are_valid
    all_demographics = StaffSurvey.all_demographics.keys | StudentSurvey.all_demographics.keys
    unless hidden_demographics.all? { |demographic| demographic.in?(all_demographics) }
      errors.add(:hidden_demographics, 'must be a list of valid demographics')
    end
  end
end
