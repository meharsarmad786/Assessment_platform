class Student < ApplicationRecord
  belongs_to :organisation
  has_many :student_surveys, dependent: :destroy
end
