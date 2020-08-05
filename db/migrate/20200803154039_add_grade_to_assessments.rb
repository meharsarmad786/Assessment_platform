class AddGradeToAssessments < ActiveRecord::Migration[6.0]
  def change
    add_column :assessments, :grade, :integer
  end
end
