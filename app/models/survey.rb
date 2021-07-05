class Survey < ApplicationRecord
  belongs_to :organisation_type
  belongs_to :respondent_type
end
