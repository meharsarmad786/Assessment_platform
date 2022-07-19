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
    all_demographics = EmployeeAssessment::ALL_DEMOGRAPHICS.map(&:to_s)
    unless hidden_demographics.all? { |demographic| demographic.in?(all_demographics) }
      errors.add(:hidden_demographics, 'must be a list of valid demographics')
    end
  end
end
