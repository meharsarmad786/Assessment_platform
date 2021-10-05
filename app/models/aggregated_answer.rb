# An AggregatedAnswer is created from the answer information,
# like answer value and question number, and the respondent's
# demographic data, like gender and religion.
class AggregatedAnswer < ApplicationRecord
  belongs_to :assessment
  belongs_to :question
  belongs_to :location, optional: true
  belongs_to :department, optional: true

  def self.filterable_attributes
    ([
      :location_id,
      :department_id,
    ] + EmployeeAssessment::FILTERABLE_DEMOGRAPHICS).freeze
  end

  def self.comments
    where.not(comments: nil)
      .pluck('comments')
      .flatten
  end

  def self.comments_for(question)
    where(question: question)
      .comments
  end
end
