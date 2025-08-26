class AddMissingFieldsToAggregatedAnswers < ActiveRecord::Migration[6.1]
  def change
    # Add missing fields for enhanced student demographics
    add_column :aggregated_answers, :pronouns, :integer
    add_column :aggregated_answers, :ethnic_group_json, :json
    add_column :aggregated_answers, :sex_not_listed_text, :string
    add_column :aggregated_answers, :pronouns_other_text, :string
    add_column :aggregated_answers, :ethnic_group_other_text, :string
  end
end
