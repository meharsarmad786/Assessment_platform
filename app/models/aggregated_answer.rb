# An AggregatedAnswer is created from the answer information,
# like answer value and question number, and the respondent's
# demographic data, like gender and religion.
class AggregatedAnswer < ApplicationRecord
  belongs_to :assessment
  belongs_to :question

  def self.filterable_attributes
    column_names.map(&:to_sym).reject do |attribute|
      [:id, :assessment_id, :question_id,
        :answer_value_chosen_option].include? attribute
    end
  end
end
