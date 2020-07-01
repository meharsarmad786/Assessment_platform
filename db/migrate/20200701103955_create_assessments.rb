class CreateAssessments < ActiveRecord::Migration[6.0]
  def up
    create_table :assessments do |t|
      t.references :organisation

      t.timestamps
    end

    # Our old assessments now become results
    rename_column :submissions, :assessment_id, :result_id
    rename_column :submissions, :assessment_type, :result_type

    add_reference :submissions, :assessment, index: true

    Submission.find_each do |submission|
      user = submission.result.user
      assessment = Assessment.create(organisation: user.owner_of)
      submission.update(assessment: assessment)
    end

    change_column_null :submissions, :assessment_id, false
  end

  def down
    remove_column :submissions, :assessment_id

    drop_table :assessments

    rename_column :submissions, :result_id, :assessment_id
    rename_column :submissions, :result_type, :assessment_type
  end
end
