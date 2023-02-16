class RemoveDisabilityFromStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    remove_column :student_surveys, :disability, :integer
  end
end
