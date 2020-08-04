class AggregateAnswersWorker
  include Sidekiq::Worker

  def perform(assessment_id)
    ActiveRecord::Base.transaction do
      # Create a load of AggregatedAnswers
      query = <<~SQL.squish
        INSERT INTO aggregated_answers ( assessment_id, question_id, answer_value_chosen_option, gender, sex, ethnic_group, sexuality, religion, parental_status, disability, belief_in_equal_opportunities, num_of_responses )
        SELECT
          submissions.assessment_id,
          questions.id as question_id,
          likert_values.chosen_option as answer_value_value,
          employee_assessments.gender,
          employee_assessments.sex,
          employee_assessments.ethnic_group,
          employee_assessments.sexuality,
          employee_assessments.religion,
          employee_assessments.parental_status,
          employee_assessments.disability,
          employee_assessments.belief_in_equal_opportunities,
          COUNT(*) as num_of_responses
        FROM submissions
        JOIN employee_assessments ON submissions.result_id = employee_assessments.id
        JOIN answers ON submissions.id = answers.submission_id
        JOIN questions ON answers.question_id = questions.id
        JOIN likert_values ON answers.answer_value_id = likert_values.id
        JOIN sections ON questions.section_id = sections.id
        WHERE sections.survey = 0
        WHERE submissions.submitted_at IS NOT NULL
        AND submissions.assessment_id = #{assessment_id}
        GROUP BY
          submissions.assessment_id,
          questions.id,
          likert_values.chosen_option,
          CUBE (
            employee_assessments.gender,
            employee_assessments.sex,
            employee_assessments.ethnic_group,
            employee_assessments.sexuality,
            employee_assessments.religion,
            employee_assessments.parental_status,
            employee_assessments.disability,
            employee_assessments.belief_in_equal_opportunities
          )
        HAVING
          COUNT(*) > #{Rails.configuration.minimum_granularity}
      SQL

      ActiveRecord::Base.connection.execute(query)

      # ... then change the state of the assessment
      Assessment.find(assessment_id).transition_to! :employee_assessment_processed
    end
  end
end
