# An AggregatedAnswer is created from the answer information,
# like answer value and question number, and the respondent's
# demographic data, like gender and religion.
class AggregatedAnswer < ApplicationRecord
  belongs_to :assessment
  belongs_to :question

  def self.filterable_attributes
    [ :location_id,
      :department_id,
      :gender,
      :sex,
      :ethnic_group,
      :sexuality,
      :religion,
      :parental_status,
      :disability,
      :belief_in_equal_opportunities ]
  end

  def self.comments_for(question)
    self.
      where(question: question).
      where.not(comments: nil).
      pluck('comments').
      flatten
  end
end
