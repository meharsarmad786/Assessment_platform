class AddStudentSurveysEnabledAtToOrganisations < ActiveRecord::Migration[6.1]
  def change
    add_column :organisations, :student_surveys_enabled_at, :datetime
  end
end
