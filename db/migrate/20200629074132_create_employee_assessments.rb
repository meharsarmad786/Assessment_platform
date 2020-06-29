class CreateEmployeeAssessments < ActiveRecord::Migration[6.0]
  def change
    create_table :employee_assessments do |t|
      # TODO: These will need to be associated with employees, eventually,
      # not users (who are our admins).
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
