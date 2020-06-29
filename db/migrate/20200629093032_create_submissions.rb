class CreateSubmissions < ActiveRecord::Migration[6.0]
  def change
    create_table :submissions do |t|
      t.datetime :submitted_at
      t.integer :assessment_id
      t.string :assessment_type, null: false

      t.timestamps
    end

    add_index :submissions, [:assessment_id, :assessment_type]

    reversible do |dir|
      dir.up do
        # Move the submitted_at column from SelfAssessments to Submissions
        SelfAssessment.find_each do |self_assessment|
          Submission.create(assessment: self_assessment, submitted_at: self_assessment.submitted_at)
        end
        remove_column :self_assessments, :submitted_at

        # Answers now belong to a Submission, not a SelfAssessment
        add_reference :answers, :submission, index: true

        Answer.find_each do |answer|
          self_assessment = SelfAssessment.find(answer.self_assessment_id)
          answer.update_column(:submission_id, self_assessment.submission.id)
        end

        change_column_null :answers, :submission_id, false
        remove_column :answers, :self_assessment_id
      end

      dir.down do
        add_column :self_assessments, :submitted_at, :datetime

        Submission.where(assessment_type: 'SelfAssessment').find_each do |submission|
          submission.assessment.update(submitted_at: submission.submitted_at)
        end

        # Put the self_assessment_id back onto Answers
        add_reference :answers, :self_assessment, index: true

        Answer.find_each do |answer|
          if answer.submission.assessment_type == 'SelfAssessment'
            answer.update(self_assessment_id: answer.submission.assessment.id)
          end
        end

        change_column_null :answers, :self_assessment_id, false
        remove_column :answers, :submission_id
      end
    end
  end
end
