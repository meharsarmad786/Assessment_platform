class Question < ApplicationRecord
  belongs_to :section
  has_many :answers, dependent: :destroy
  has_many :aggregated_answers, dependent: :destroy

  enum response_type: { likert: 0, progress: 1, tick: 2 }

  # Tickbox questions must have a set of options
  validates_presence_of :options, if: :tick?

  def has_recommended_resources?
    resource_one.present? || resource_two.present? || resource_three.present?
  end

  def is_progress?
    response_type.to_sym == :progress
  end
end
