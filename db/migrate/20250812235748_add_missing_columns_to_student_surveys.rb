class AddMissingColumnsToStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    add_column :student_surveys, :sex_not_listed_text, :string
    add_column :student_surveys, :pronouns_other_text, :string
    add_column :student_surveys, :ethnic_group_other_text, :string
  end
end
