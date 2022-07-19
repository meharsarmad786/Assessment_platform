class Country < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validate :hidden_demographics_are_valid

  def hidden_demographics_str
    hidden_demographics.map(&:capitalize).join(', ')
  end

  private

  def hidden_demographics_are_valid
    all_demographics = EmployeeAssessment::ALL_DEMOGRAPHICS.map(&:to_s)
    unless hidden_demographics.all? { |demographic| demographic.in?(all_demographics) }
      errors.add(:hidden_demographics, 'must be a list of valid demographics')
    end
  end
end
