class CreateStudentSurveys < ActiveRecord::Migration[6.1]
  def change
    create_table :student_surveys do |t|
      t.references :student, null: false, foreign_key: true
      t.integer :sex
      t.integer :ethnic_group
      t.integer :disability
      t.integer :identifies_disability_as
      t.integer :religion
      t.integer :age_group
      t.integer :parental_status
      t.integer :single_parent
      t.integer :socio_economic_status

      t.timestamps
    end
  end
end
