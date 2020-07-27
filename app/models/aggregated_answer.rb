# An AggregatedAnswer is created from the answer information,
# like answer value and question number, and the respondent's
# demographic data, like gender and religion.
class AggregatedAnswer < ApplicationRecord
  belongs_to :assessment
  belongs_to :question
end
