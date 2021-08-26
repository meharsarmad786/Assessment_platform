class AddDemographicsVersionToSurveys < ActiveRecord::Migration[6.1]
  def up
    add_column :surveys, :demographics_version, :integer
    Survey.update_all(demographics_version: :v1_2020)
    change_column_null :surveys, :demographics_version, false
  end

  def down
    message = <<-WARNING
      When running forwards this migration updates all existing Surveys.
      This means the migration is not idempotent, so rolling back and
      rolling back and re-running the migration may lead to different data.
      WARNING
    raise message
  end
end
