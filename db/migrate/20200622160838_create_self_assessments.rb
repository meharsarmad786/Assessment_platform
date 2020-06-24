class CreateSelfAssessments < ActiveRecord::Migration[6.0]
  def change
    create_table :self_assessments do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :submitted_at

      t.timestamps
    end
  end
end
