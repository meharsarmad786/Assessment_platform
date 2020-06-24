class SelfAssessment < ApplicationRecord
  belongs_to :user
  
  validates :gender_pay_gap, presence: true
  validates :female_led, :equal_leadership, :equal_management,
    inclusion: {in: [true, false]}
end
