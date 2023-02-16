class Question < ApplicationRecord
  belongs_to :section
  has_one :survey, through: :section
  has_many :answers, dependent: :destroy
  has_many :aggregated_answers, dependent: :destroy
  belongs_to :parent_question, class_name: 'Question', optional: true
  has_many :child_questions, class_name: 'Question', foreign_key: 'parent_question_id', dependent: :destroy
  has_many :recommendations, dependent: :destroy
  belongs_to :old_question, class_name: 'Question', optional: true
  has_many :new_questions, class_name: 'Question', foreign_key: 'old_question_id', dependent: :nullify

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
  #
  # It's important to use aggregated answers here, not the assessment overall,
  # because the answers may have been filtered, and in that situation we would
  # also need to hide the child question.
  def self.with_minimum_response_counts_for(aggregated_answers)
    # Construct a string of SQL that acts as the conditional clause that we
    # can use to filter the question relation we are acting upon
    subquery_for_conditional =
      # Use aggregated answers
      aggregated_answers
        .select('question_id')
        .where(question: all)
        .group('question_id')
        .having('sum(num_of_responses) > ?', Rails.configuration.minimum_granularity)
        .to_sql

    where("questions.id IN (#{subquery_for_conditional})")
  end

  def question_can_be_important
    return unless response_type == 'tick' && important == true

    errors.add(:tick, 'can not be important')
  end

  # TODO: include student survey questions
  def can_be_mapped?
    likert? && survey.employee?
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

  def survey_type
    if survey.respondent_type == 'employee'
      'staff'
    else
      survey.respondent_type
    end
  end

  def deep_copy_to!(new_section)
    # don't copy child questions twice
    return if parent_question_id.present?

    new_question = self.dup
    new_question.section = new_section
    new_question.save

    # if this question is a parent, copy the child questions
    if child_questions.any?
      child_questions.each do |original_child_question|
        new_child_question = self.dup
        new_child_question.old_question = nil
        new_child_question.parent_question = new_question
        new_child_question.section = new_section
        new_child_question.save

        # Copy the child question recommendations
        if original_child_question.recommendations.any?
          original_child_question.recommendations.each do |original_recommendation|
            new_recommendation = original_recommendation.copy_to(new_child_question)
            new_recommendation.save
          end
        end
      end
    end

    # Copy this question's recommendations
    if recommendations.any?
      recommendations.each do |original_recommendation|
        new_recommendation = original_recommendation.copy_to(new_question)
        new_recommendation.save
      end
    end

    new_question
  end

  def copy_recommendations_to!(new_question)
    recommendations.each do |original_recommendation|
      new_recommendation = original_recommendation.copy_to(new_question)
      new_recommendation.save
    end
  end
end
