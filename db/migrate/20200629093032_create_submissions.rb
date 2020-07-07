class CreateSubmissions < ActiveRecord::Migration[6.0]
  def change
    create_table :submissions do |t|
      t.datetime :submitted_at
      t.integer :assessment_id
      t.string :assessment_type, null: false

      t.timestamps
    end

    add_index :submissions, [:assessment_id, :assessment_type]

    # See discussion: https://github.com/thegec/assessment_platform/pull/27/files#r449560296
    if SelfAssessment.any?
      raise "Sorry, this migration cannot migrate data any more because
      we changed the names of some associations. If you need to run this
      migration against real data, you'll need to rewrite the migration
      again, but we decided to leave it. The original code is still in the
      migration".squish
    end

    # We can still do this tho...
    remove_column :self_assessments, :submitted_at, :datetime
    add_reference :answers, :submission, index: true
    change_column_null :answers, :submission_id, false
    remove_reference :answers, :self_assessment, index: true

    # Original migration code follows...
    #
    # reversible do |dir|
    #   dir.up do
    #     # Move the submitted_at column from SelfAssessments to Submissions
    #     SelfAssessment.find_each do |self_assessment|
    #       Submission.create(assessment: self_assessment, submitted_at: self_assessment.submitted_at)
    #     end
    #     remove_column :self_assessments, :submitted_at

    #     # Answers now belong to a Submission, not a SelfAssessment
    #     add_reference :answers, :submission, index: true

    #     Answer.find_each do |answer|
    #       self_assessment = SelfAssessment.find(answer.self_assessment_id)
    #       answer.update_column(:submission_id, self_assessment.submission.id)
    #     end

    #     change_column_null :answers, :submission_id, false
    #     remove_column :answers, :self_assessment_id
    #   end

    #   dir.down do
    #     add_column :self_assessments, :submitted_at, :datetime

    #     Submission.where(assessment_type: 'SelfAssessment').find_each do |submission|
    #       submission.assessment.update(submitted_at: submission.submitted_at)
    #     end

    #     # Put the self_assessment_id back onto Answers
    #     add_reference :answers, :self_assessment, index: true

    #     Answer.find_each do |answer|
    #       if answer.submission.assessment_type == 'SelfAssessment'
    #         answer.update(self_assessment_id: answer.submission.assessment.id)
    #       end
    #     end

    #     change_column_null :answers, :self_assessment_id, false
    #     remove_column :answers, :submission_id
    #   end
    # end
  end
end
