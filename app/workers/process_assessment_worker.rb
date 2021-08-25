class ProcessAssessmentWorker
  include Sidekiq::Worker

  def perform(assessment_id)
    @assessment = Assessment.find assessment_id
    ActiveRecord::Base.transaction do
      # Clear 'em out, in case this is being run twice for some reason
      @assessment.aggregated_answers.delete_all

      aggregate_likert_answers!
      aggregate_likert_na_answers!
      aggregate_tick_answers!
      calculate_mark!
      # nil all the demographic data
      @assessment.employee_assessments.update_all({
        employee_id: nil,
        sex: nil,
        gender: nil,
        sexuality: nil,
        religion: nil,
        parental_status: nil,
        disability: nil,
        belief_in_equal_opportunities: nil,
        ethnic_group: nil
      })
      # ... then change the state of the assessment
      @assessment.transition_to! :employee_assessment_processed
    end
  end

  def aggregate_tick_answers!
    # This query works as follows:
    #
    # 1. For each answer to a tickbox question, spin out all the ticked/
    #    unticked options into their own rows. This is why we make sure
    #    each answer contains all the options, not just the ticked ones.
    #
    # 2. Aggregate up tickbox question option answers to give the percentages
    #    of ticked/unticked for each combination of demographics.
    #
    # 3. Aggregate those results up into AggregatedAnswer rows, where the
    #    answer_value_chosen_option is a jsonb object of tickbox options
    #    and the percentage they were chosen.
    #
    # 4. _Finally_, tack on the comments to the aggregated percentages.
    #
    # It's pretty long, but only really because of the amount of points we
    # group by. There's one piece of weirdness, and that's the
    # sum(total)/count(*) to give num_of_responses. This is my weird workaround
    # for the fact that we can only calculate the total further up, by then we
    # need to do more grouping. In MySQL, you'd do ANY(total). I hate queries
    # that need this because it feels like you've not architected it the way
    # the RDBMS wants you to, but I couldn't think of a different way of doing
    # it.
    query = <<~SQL.squish
      WITH
        results AS (
          SELECT
            submissions.assessment_id,
            questions.id as question_id,
            (jsonb_each(tick_values.options)).key AS option,
            (jsonb_each(tick_values.options)).value AS value,
            locations.id AS location_id,
            departments.id AS department_id,
            employee_assessments.gender,
            employee_assessments.sex,
            employee_assessments.ethnic_group,
            employee_assessments.sexuality,
            employee_assessments.religion,
            employee_assessments.parental_status,
            employee_assessments.disability,
            employee_assessments.belief_in_equal_opportunities,
            COUNT(*)
          FROM
            submissions
            JOIN employee_assessments
                 ON submissions.result_id = employee_assessments.id
            JOIN answers ON submissions.id = answers.submission_id
            JOIN questions ON answers.question_id = questions.id
            JOIN tick_values ON answers.answer_value_id = tick_values.id
            JOIN sections ON questions.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
            LEFT JOIN locations ON submissions.location_id = locations.id
            LEFT JOIN departments ON submissions.department_id = departments.id
          WHERE surveys.id = #{@assessment.employee_survey.id}
            AND answers.answer_value_type = 'TickValue'
            AND submissions.assessment_id = #{@assessment.id}
          GROUP BY
            submissions.assessment_id, questions.id, option, value,
            locations.id, departments.id, gender, sex, ethnic_group, sexuality,
            religion, parental_status, disability, belief_in_equal_opportunities
        ),
        comments AS (
          SELECT answers.comment, answers.question_id
          FROM
            answers
            JOIN submissions on answers.submission_id = submissions.id
            JOIN questions ON answers.question_id = questions.id
            JOIN sections ON questions.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
          WHERE
            surveys.id = #{@assessment.employee_survey.id}
            AND answers.answer_value_type = 'TickValue'
            AND submissions.assessment_id = #{@assessment.id}
            AND comment IS NOT NULL
        ),
        percentages AS (
          SELECT
            assessment_id,
            question_id,
            location_id,
            department_id,
            gender,
            sex,
            ethnic_group,
            sexuality,
            religion,
            parental_status,
            disability,
            belief_in_equal_opportunities,
            option,
            sum(value::integer * count) / sum(count) AS value,
            sum(count) AS total
          FROM
            results
          GROUP BY
            assessment_id, question_id, option, location_id, department_id,
            gender, sex, ethnic_group, sexuality, religion, parental_status,
            disability, belief_in_equal_opportunities
        ),
        aggregated_percentages AS (
          SELECT
            assessment_id,
            percentages.question_id,
            jsonb_object_agg(option, value) AS answer_value_chosen_option,
            location_id,
            department_id,
            gender,
            sex,
            ethnic_group,
            sexuality,
            religion,
            parental_status,
            disability,
            belief_in_equal_opportunities,
            sum(total) / count(*) AS num_of_responses
          FROM
            percentages
          GROUP BY
            assessment_id, percentages.question_id, location_id, department_id,
            gender, sex, ethnic_group, sexuality, religion, parental_status,
            disability, belief_in_equal_opportunities
        )
      INSERT INTO aggregated_answers (
        assessment_id, question_id, answer_value_chosen_option, location_id,
        department_id, gender, sex, ethnic_group, sexuality, religion,
        parental_status, disability, belief_in_equal_opportunities,
        num_of_responses, comments
      )
      SELECT
        aggregated_percentages.*,
        (
          SELECT array_agg(comments.comment)
          FROM comments
          WHERE question_id = aggregated_percentages.question_id
        ) AS comments
      FROM aggregated_percentages
    SQL

    ActiveRecord::Base.connection.execute(query)
  end

  def aggregate_likert_answers!
    # Create a load of AggregatedAnswers
    query = <<~SQL.squish
      INSERT INTO aggregated_answers ( assessment_id, question_id,
        answer_value_chosen_option, location_id, department_id, gender, sex,
        ethnic_group, sexuality, religion, parental_status, disability,
        belief_in_equal_opportunities, num_of_responses, comments )
      SELECT
        submissions.assessment_id,
        questions.id AS question_id,
        to_jsonb(likert_values.chosen_option) AS answer_value_value,
        locations.id AS location_id,
        departments.id AS department_id,
        employee_assessments.gender,
        employee_assessments.sex,
        employee_assessments.ethnic_group,
        employee_assessments.sexuality,
        employee_assessments.religion,
        employee_assessments.parental_status,
        employee_assessments.disability,
        employee_assessments.belief_in_equal_opportunities,
        COUNT(*) AS num_of_responses,
        array_agg(comment) FILTER (WHERE comment IS NOT NULL)
      FROM submissions
      JOIN employee_assessments ON submissions.result_id = employee_assessments.id
      JOIN answers ON submissions.id = answers.submission_id
      JOIN questions ON answers.question_id = questions.id
      JOIN likert_values ON answers.answer_value_id = likert_values.id
      JOIN sections ON questions.section_id = sections.id
      JOIN surveys ON sections.survey_id = surveys.id
      LEFT JOIN locations ON submissions.location_id = locations.id
      LEFT JOIN departments ON submissions.department_id = departments.id
      WHERE surveys.id = #{@assessment.employee_survey.id}
      AND submissions.submitted_at IS NOT NULL
      AND submissions.assessment_id = #{@assessment.id}
      AND answers.answer_value_type = 'LikertValue'
      GROUP BY
        submissions.assessment_id,
        questions.id,
        likert_values.chosen_option,
        locations.id,
        departments.id,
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

  def aggregate_likert_na_answers!
    # Create a load of AggregatedAnswers
    query = <<~SQL.squish
      INSERT INTO aggregated_answers ( assessment_id, question_id,
        answer_value_chosen_option, location_id, department_id, gender, sex,
        ethnic_group, sexuality, religion, parental_status, disability,
        belief_in_equal_opportunities, num_of_responses, comments )
      SELECT
        submissions.assessment_id,
        questions.id AS question_id,
        to_jsonb(likert_na_values.chosen_option) AS answer_value_value,
        locations.id AS location_id,
        departments.id AS department_id,
        employee_assessments.gender,
        employee_assessments.sex,
        employee_assessments.ethnic_group,
        employee_assessments.sexuality,
        employee_assessments.religion,
        employee_assessments.parental_status,
        employee_assessments.disability,
        employee_assessments.belief_in_equal_opportunities,
        COUNT(*) AS num_of_responses,
        array_agg(comment) FILTER (WHERE comment IS NOT NULL)
      FROM submissions
      JOIN employee_assessments ON submissions.result_id = employee_assessments.id
      JOIN answers ON submissions.id = answers.submission_id
      JOIN questions ON answers.question_id = questions.id
      JOIN likert_na_values ON answers.answer_value_id = likert_na_values.id
      JOIN sections ON questions.section_id = sections.id
      LEFT JOIN locations ON submissions.location_id = locations.id
      LEFT JOIN departments ON submissions.department_id = departments.id
      WHERE sections.survey_id = #{@assessment.employee_survey.id}
      AND submissions.submitted_at IS NOT NULL
      AND submissions.assessment_id = #{@assessment.id}
      AND answers.answer_value_type = 'LikertNaValue'
      GROUP BY
        submissions.assessment_id,
        questions.id,
        likert_na_values.chosen_option,
        locations.id,
        departments.id,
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

  # This method adds an integer mark to an assessment. If 60% of answers to a
  # question are positive, the question is marked as Positive. The
  # assessment's mark is the percentage of questions in the assessment that are
  # Positive.
  #
  # Caution! Strange things will happen to the mark score if you have no
  # likert answers in the submissions, e.g. in a v. limited test case.
  def calculate_mark!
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
        JOIN surveys ON sections.survey_id = surveys.id
        JOIN assessment_surveys ON surveys.id = assessment_surveys.survey_id
        WHERE assessment_surveys.assessment_id = #{@assessment.id}
        AND surveys.respondent_type = 0
        AND submissions.assessment_id = #{@assessment.id}
        GROUP BY questions.id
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
      WHERE id = #{@assessment.id}
    SQL

    ActiveRecord::Base.connection.execute(query)
  end
end
