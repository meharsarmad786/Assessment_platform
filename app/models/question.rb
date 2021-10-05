class Question < ApplicationRecord
  belongs_to :section
  has_one :survey, through: :section
  has_many :answers, dependent: :destroy
  has_many :aggregated_answers, dependent: :destroy
  belongs_to :parent_question, class_name: 'Question', optional: true
  has_many :child_questions, class_name: 'Question', foreign_key: 'parent_question_id'
  has_many :recommendations, dependent: :destroy
  belongs_to :old_question, class_name: 'Question', optional: true

  enum response_type: { likert: 0, progress: 1, tick: 2, likert_na: 3 }
  has_rich_text :why_important

  validates :title, :number, presence: true
  validates_uniqueness_of :number, scope: [:section, :parent_question]
  validate :old_question_unique_in_this_survey
  validate :mapped_to_question_of_same_type
  validate :question_can_be_important
  # Tickbox questions must have a set of options
  validates_presence_of :options, if: :tick?

  scope :required, -> { where(required: true) }
  scope :not_required, -> { where(required: false) }
  scope :roots, -> { where(parent_question: nil) }

  # Limit a set of questions to only ones that have been responded to by enough
  # people in an assessment.
  def self.with_minimum_response_counts_for(assessment)
    conditional_clause = if assessment.in_state? :employee_assessment_processed
      # Use aggregated answers
      AggregatedAnswer
        .where(assessment: assessment)
        .where(question: all)
        .having('sum(num_of_responses) > ?', Rails.configuration.minimum_granularity)
        .group('question_id')
        .select('question_id')
        .to_sql
    else
      # Use submissions
      Answer
        .joins(:submission)
        .where(question: all)
        .where(submissions: { assessment: assessment })
        .where.not(submissions: { submitted_at: nil })
        .group('question_id')
        .having('count(answers.id) > ?', Rails.configuration.minimum_granularity)
        .select('question_id')
        .to_sql
    end

    where("questions.id IN (#{conditional_clause})")
  end

  def question_can_be_important
    return unless response_type == 'tick' && important == true

    errors.add(:tick, 'can not be important')
  end

  # Check that the old_question has the same response type as the question.
  # Currently we only allow the mapping of likert questions to old likert or
  # likert_na questions.
  def mapped_to_question_of_same_type
    if old_question.present? && !(old_question.likert? || old_question.likert_na?)
      errors.add(:old_question, "must match the question's response type")
    end
  end

  # Within the scope of a survey, only one question has a
  # particular old_question.
  def old_question_unique_in_this_survey
    if old_question.present?
      not_unique = Question.joins(:section)
        .where(
          old_question_id: old_question.id,
          section: { survey_id: survey.id }
        )
        .where.not(id: id)
        .any?
      if not_unique
        errors.add(:old_question, 'has already been associated with another question in this survey')
      end
    end
  end

  # For editing
  def options_as_string
    options&.join("\n")
  end

  def has_recommended_resources?
    [resource_one, resource_two, resource_three].any?(&:present?)
  end

  def resource_ids
    [resource_one, resource_two, resource_three].compact
  end

  def number_as_text
    if parent_question
      parent_question.number_as_text + ".#{number}"
    else
      "#{section.number}.#{number}"
    end
  end
end
