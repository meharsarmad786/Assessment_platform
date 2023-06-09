class MigrationSurvey < ActiveRecord::Base
  self.table_name = 'surveys'

  enum demographics_version: { v1: 0, v2: 1 }, _suffix: 'demographics'

  validates :demographics_version, presence: true,
    if: proc { |s| s.employee? }
end

class AddDemographicsVersionToSurveys < ActiveRecord::Migration[6.1]
  def up
    add_column :surveys, :demographics_version, :integer
    MigrationSurvey.where(respondent_type: :employee).update_all(demographics_version: :v1)
  end

  def down
    message = <<-WARNING
      When running forwards this migration updates all existing employee Surveys.
      This means the migration is not idempotent, so rolling back and
      and re-running the migration may lead to different data.
      WARNING
    raise message
  end
end
