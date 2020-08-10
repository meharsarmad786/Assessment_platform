class ProcessAssessmentWorker
  include Sidekiq::Worker

  def perform(assessment_id)
    ActiveRecord::Base.transaction do
      aggregated_answers(assessment_id)
      calculate_mark(assessment_id)
      # ... then change the state of the assessment
      Assessment.find(assessment_id).transition_to! :employee_assessment_processed
    end
  end

  def aggregated_answers(assessment_id)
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
      AND submissions.submitted_at IS NOT NULL
      AND submissions.assessment_id = #{assessment_id}
      AND answers.answer_value_type = 'LikertValue'
      GROUP BY
        submissions.assessment_id,
        questions.id,
        likert_values.chosen_option,
        employee_assessments.gender,
        employee_assessments.sex,
        employee_assessments.ethnic_group,
        employee_assessments.sexuality,
        employee_assessments.religion,
        employee_assessments.parental_status,
        employee_assessments.disability,
        employee_assessments.belief_in_equal_opportunities
    SQL

    ActiveRecord::Base.connection.execute(query)
  end

  # This method adds an integer mark to an assessment.
  # If 60% of answers to a question are positive, the question is marked as Positive.
  # The assessment's mark is the percentage of questions in the assessment that are Positive.
  def calculate_mark(assessment_id)
    # Update the assessment with a mark
    query = <<~SQL.squish
      WITH question_totals AS (
        SELECT
          questions.id AS question_id,
          COUNT(*) FILTER (
            WHERE (
              (likert_values.chosen_option > #{LikertValue.chosen_options["neutral"]} AND questions.reverse_score = False)
              OR (likert_values.chosen_option < #{LikertValue.chosen_options["neutral"]} AND questions.reverse_score = True)
            )
          ) AS good_total,
          COUNT(*) AS total
        FROM submissions
        JOIN answers ON submissions.id = answers.submission_id
        JOIN questions ON answers.question_id = questions.id
        JOIN likert_values ON answers.answer_value_id = likert_values.id
        JOIN sections ON questions.section_id = sections.id
        WHERE sections.survey = 0
        AND submissions.assessment_id = #{assessment_id}
        GROUP BY questions.id
      ),
      question_marks AS (
        SELECT
          question_totals.question_id,
          (CASE
            WHEN CAST(question_totals.good_total AS FLOAT) / CAST(question_totals.total AS FLOAT) >= 0.6
            THEN True
            ELSE False
          END) AS good
        FROM question_totals
      ),
      overall_mark AS (
        SELECT
          CAST(
            ROUND(
              (CAST((COUNT(*) FILTER (WHERE question_marks.good)) AS FLOAT) / CAST(COUNT(*) AS FLOAT)) * 100
            ) AS INT
          ) AS mark
        FROM question_marks
      )

      UPDATE assessments
      SET mark = overall_mark.mark
      FROM overall_mark
      WHERE id = #{assessment_id}
    SQL

    ActiveRecord::Base.connection.execute(query)
  end
end
