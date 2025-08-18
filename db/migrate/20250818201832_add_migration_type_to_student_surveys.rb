class AddMigrationTypeToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :student_surveys, :migration_type, :integer
  end
end
