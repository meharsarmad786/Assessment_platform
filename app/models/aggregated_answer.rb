# An AggregatedAnswer is created from the answer information,
# like answer value and question number, and the respondent's
# demographic data, like gender and religion.
class AggregatedAnswer < ApplicationRecord
  belongs_to :assessment
  belongs_to :question
  belongs_to :location, optional: true
  belongs_to :department, optional: true

  def self.filterable_attributes
    [
      :location_id,
      :department_id,
      :gender,
      :sex,
      :ethnic_group,
      :sexuality,
      :religion,
      :parental_status,
      :disability,
      :belief_in_equal_opportunities,

      # V2 attributes, minus a couple of disability ones
      # which we collect, but don't allow filtering on (they're
      # for the demographic infographic, later)
      :age,
      :single_parent,
      :pregnancy,
      :socio_economic_status
    ].freeze
  end

  def self.comments_for(question)
    where(question: question)
      .where.not(comments: nil)
      .pluck("comments")
      .flatten
  end
end
