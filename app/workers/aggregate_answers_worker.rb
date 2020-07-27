class AggregateAnswersWorker
  include Sidekiq::Worker

  def perform(assessment_id)
    begin
      ActiveRecord::Base.transaction do
        # Create a load of AggregatedAnswers
        query = <<~SQL.squish
          INSERT INTO aggregated_answers ( assessment_id, question_id, answer_value_chosen_option, gender, religion, count )
          SELECT
            submissions.assessment_id,
            questions.id as question_id,
            likert_values.chosen_option as answer_value_value,
            employee_assessments.gender,
            employee_assessments.religion,
            COUNT(*)
          FROM submissions
          JOIN employee_assessments ON submissions.result_id = employee_assessments.id
          JOIN answers ON submissions.id = answers.submission_id
          JOIN questions ON answers.question_id = questions.id
          JOIN likert_values ON answers.answer_value_id = likert_values.id
          WHERE submissions.assessment_id = #{assessment_id}
          GROUP BY
            submissions.assessment_id,
            questions.id,
            likert_values.chosen_option,
            employee_assessments.gender,
            employee_assessments.religion
        SQL

        ActiveRecord::Base.connection.execute(query)

        # ... then change the state of the assessment
        Assessment.find(assessment_id).transition_to! :employee_assessment_processed
      end
    rescue Exception => e
      Rollbar.error e, "Error Aggregating the answers #{assessment_id}"
    end
  end
end
