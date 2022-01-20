# This class adds an integer mark to an assessment. If 60% of answers to a
# question are positive, the question is marked as Positive. The
# assessment's mark is the percentage of questions in the assessment that are
# Positive.
#
# Caution! Strange things will happen to the mark score if you have no
# likert answers in the submissions, e.g. in a v. limited test case.
class AssessmentMarker
  def initialize(assessment_id)
    @assessment_id = assessment_id
  end

  # Update the assessment with a mark
  def mark!
    query = <<~SQL.squish
      /* Calculate question totals for likert questions */
      WITH likert_question_totals AS (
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
        JOIN surveys ON sections.survey_id = surveys.id
        JOIN assessment_surveys ON surveys.id = assessment_surveys.survey_id
        WHERE assessment_surveys.assessment_id = #{@assessment_id}
        AND surveys.respondent_type = 0
        AND submissions.assessment_id = #{@assessment_id}
        /* Only likert questions */
        AND questions.response_type = #{Question.response_types["likert"]}
        GROUP BY questions.id
      ),
      /* Do the same for likert + NA questions (the only difference is the
         polymorphic join to answer values) */
      likert_na_question_totals AS (
        SELECT
          questions.id AS question_id,
          COUNT(*) FILTER (
            WHERE (
              (likert_na_values.chosen_option > #{LikertNaValue.chosen_options["neutral"]} AND questions.reverse_score = False AND likert_na_values.chosen_option <> #{LikertNaValue.chosen_options["na"]})
              OR (likert_na_values.chosen_option < #{LikertNaValue.chosen_options["neutral"]} AND questions.reverse_score = True)
            )
          ) AS good_total,
          COUNT(*) AS total
        FROM submissions
        JOIN answers ON submissions.id = answers.submission_id
        JOIN questions ON answers.question_id = questions.id
        JOIN likert_na_values ON answers.answer_value_id = likert_na_values.id
        JOIN sections ON questions.section_id = sections.id
        JOIN surveys ON sections.survey_id = surveys.id
        JOIN assessment_surveys ON surveys.id = assessment_surveys.survey_id
        WHERE assessment_surveys.assessment_id = #{@assessment_id}
        AND surveys.respondent_type = 0
        AND submissions.assessment_id = #{@assessment_id}
        /* Only Likert NA questions */
        AND questions.response_type = #{Question.response_types["likert_na"]}
        GROUP BY questions.id
      ),
      /* Union them together for simple queries further down */
      question_totals AS (
        SELECT * FROM likert_question_totals
        UNION ALL
        SELECT * FROM likert_na_question_totals
      ),
      question_marks AS (
        SELECT
          question_totals.question_id,
          (CASE
            WHEN CAST(question_totals.good_total AS FLOAT) / NULLIF(CAST(question_totals.total AS FLOAT), 0) >= 0.6
            THEN True
            ELSE False
          END) AS good
        FROM question_totals
      ),
      overall_mark AS (
        SELECT
          CAST(
            ROUND(
              (CAST((COUNT(*) FILTER (WHERE question_marks.good)) AS FLOAT) / NULLIF(CAST(COUNT(*) AS FLOAT), 0)) * 100
            ) AS INT
          ) AS mark
        FROM question_marks
      )

      UPDATE assessments
      SET mark = overall_mark.mark
      FROM overall_mark
      WHERE id = #{@assessment_id}
    SQL

    ActiveRecord::Base.connection.execute(query)
  end
end
