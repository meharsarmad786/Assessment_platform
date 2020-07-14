class AssessmentTransition < ApplicationRecord
  include Statesman::Adapters::ActiveRecordTransition

  belongs_to :assessment, inverse_of: :assessment_transitions

  after_destroy :update_most_recent, if: :most_recent?

  private

  def update_most_recent
    last_transition = assessment.assessment_transitions.order(:sort_key).last
    return unless last_transition.present?
    last_transition.update_column(:most_recent, true)
  end
end
