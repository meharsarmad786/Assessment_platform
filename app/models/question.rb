class Question < ApplicationRecord
  belongs_to :section
  has_one :survey, through: :section
  has_many :answers, dependent: :destroy
  has_many :aggregated_answers, dependent: :destroy
  belongs_to :parent_question, class_name: "Question", optional: true
  has_many :child_questions, class_name: "Question", foreign_key: "parent_question_id"
  has_many :recommendations, dependent: :destroy
  enum response_type: { likert: 0, progress: 1, tick: 2, likert_na: 3 }
  belongs_to :old_question, class_name: "Question", optional: true

  validates :title, :number, presence: true
  validates_uniqueness_of :number, scope: [:section, :parent_question]
  validate :mapped_to_question_of_same_type

  # Tickbox questions must have a set of options
  validates_presence_of :options, if: :tick?

  scope :required, -> { where(required: true) }
  scope :not_required, -> { where(required: false) }
  scope :roots, -> { where(parent_question: nil) }

  # Check that the old_question has the same response type as the question.
  # Currently we only allow the mapping of likert questions to old likert or
  # likert_na questions.
  def mapped_to_question_of_same_type
    if old_question.present? && !(old_question.likert? || old_question.likert_na?)
      errors.add(:old_question, "must match the question's response type")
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
