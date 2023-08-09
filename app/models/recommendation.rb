class Recommendation < ApplicationRecord
  belongs_to :question
  has_rich_text :body

  validate :question_cannot_belong_to_a_self_assessment
  validates_presence_of :title, :body, :category, :position
  validates :position, uniqueness: { scope: :question }, numericality: { greater_than: 0 }

  enum category: {
    collaboration: 0, communication: 1, education: 2, practice_and_policy: 3
  }

  def question_cannot_belong_to_a_self_assessment
    errors.add(:question_id, 'cannot belong to a Self-assessment') if question.section.survey.representative?
  end

  def survey_type
    question.survey_type
  end

  def copy_to(new_question)
    new_recommendation = dup
    new_recommendation.body = body
    new_recommendation.question = new_question
    new_recommendation
  end
end
