class AssessmentTransition < ApplicationRecord
  include Statesman::Adapters::ActiveRecordTransition

  belongs_to :assessment, inverse_of: :assessment_transitions
end
