# An AggregatedAnswer is created from the answer information,
# like answer value and question number, and the respondent's
# demographic data, like gender and religion.
class AggregatedAnswer < ApplicationRecord
  belongs_to :assessment
  belongs_to :question
  belongs_to :location, optional: true
  belongs_to :department, optional: true

  def self.comments
    where.not(comments: nil)
      .pluck('comments')
      .flatten
  end

  def self.comments_for(question, location)
    agg_answers = where(question: question)
    agg_answers = agg_answers.where(location: location) if location.present?
    agg_answers.comments
  end
end
