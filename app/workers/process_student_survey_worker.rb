# This worker takes an assessment id and will close the student survey
# for that assessment. We aggregate all of the answers and create
# AggregatedAnswers using the demographic data.
# This worker is very similar to the ProcessAssessmentWorker which does the
# same but for staff surveys.
# TODO: Can we refactor these 2 workers to share methods?
class ProcessStudentSurveyWorker
  include Sidekiq::Worker

  def perform(assessment_id)
    @assessment = Assessment.find assessment_id
    raise 'Student surveys not enabled' unless @assessment.student_surveys_enabled?
    raise 'Student surveys not launched' unless @assessment.student_surveys_launched?
    raise 'Student surveys already processed' if @assessment.student_surveys_processed?

    ActiveRecord::Base.transaction do
      aggregate_likert_answers!
      aggregate_likert_na_answers!
      aggregate_tick_answers!

      # nullify assessment's student surveys demographic data for anonymity
      @assessment.student_surveys.update_all(nullifying_hash)
      # ...then close the student survey
      @assessment.update! student_survey_processed_at: Time.now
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
            #{demographics_table_str},
            COUNT(*)
          FROM
            submissions
            JOIN student_surveys
                 ON submissions.result_id = student_surveys.id
            JOIN answers ON submissions.id = answers.submission_id
            JOIN questions ON answers.question_id = questions.id
            JOIN tick_values ON answers.answer_value_id = tick_values.id
            JOIN sections ON questions.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
            LEFT JOIN locations ON submissions.location_id = locations.id
            LEFT JOIN departments ON submissions.department_id = departments.id
          WHERE surveys.id = #{@assessment.student_survey.id}
            AND answers.answer_value_type = 'TickValue'
            AND submissions.assessment_id = #{@assessment.id}
          GROUP BY
            submissions.assessment_id, questions.id, option, value,
            locations.id, departments.id, #{demographics_str}
        ),
        comments AS (
          SELECT
            answers.comment,
            answers.question_id,
            location_id,
            department_id,
            #{demographics_str}
          FROM
            answers
            JOIN submissions on answers.submission_id = submissions.id
            JOIN student_surveys
                 ON submissions.result_id = student_surveys.id
            JOIN questions ON answers.question_id = questions.id
            JOIN sections ON questions.section_id = sections.id
            JOIN surveys ON sections.survey_id = surveys.id
          WHERE
            surveys.id = #{@assessment.student_survey.id}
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
            #{demographics_str},
            option,
            sum(value::integer * count) / sum(count) AS value,
            sum(count) AS total
          FROM
            results
          GROUP BY
            assessment_id, question_id, option, location_id, department_id,
            #{demographics_str}
        ),
        aggregated_percentages AS (
          SELECT
            assessment_id,
            percentages.question_id,
            jsonb_object_agg(option, value) AS answer_value_chosen_option,
            location_id,
            department_id,
            #{demographics_str},
            sum(total) / count(*) AS num_of_responses
          FROM
            percentages
          GROUP BY
            assessment_id, percentages.question_id, location_id, department_id,
            #{demographics_str}
        )
      INSERT INTO aggregated_answers (
        assessment_id, question_id, answer_value_chosen_option, location_id,
        department_id, #{demographics_str}, num_of_responses, comments
      )
      SELECT
        aggregated_percentages.*,
        (
          SELECT array_agg(comments.comment)
          FROM comments
          WHERE question_id = aggregated_percentages.question_id
          AND #{demographics_equal_between("comments", "aggregated_percentages")}
          AND comments.location_id IS NOT DISTINCT FROM aggregated_percentages.location_id
          AND comments.department_id IS NOT DISTINCT FROM aggregated_percentages.department_id
        ) AS comments
      FROM aggregated_percentages
    SQL

    ActiveRecord::Base.connection.execute(query)
  end

  def aggregate_likert_answers!
    # Create a load of AggregatedAnswers
    query = <<~SQL.squish
      INSERT INTO aggregated_answers ( assessment_id, question_id,
        answer_value_chosen_option, location_id, department_id,
        #{demographics_str}, num_of_responses, comments )
      SELECT
        submissions.assessment_id,
        questions.id AS question_id,
        to_jsonb(likert_values.chosen_option) AS answer_value_value,
        locations.id AS location_id,
        departments.id AS department_id,
        #{demographics_table_str},
        COUNT(*) AS num_of_responses,
        array_agg(comment) FILTER (WHERE comment IS NOT NULL)
      FROM submissions
      JOIN student_surveys ON submissions.result_id = student_surveys.id
      JOIN answers ON submissions.id = answers.submission_id
      JOIN questions ON answers.question_id = questions.id
      JOIN likert_values ON answers.answer_value_id = likert_values.id
      JOIN sections ON questions.section_id = sections.id
      JOIN surveys ON sections.survey_id = surveys.id
      LEFT JOIN locations ON submissions.location_id = locations.id
      LEFT JOIN departments ON submissions.department_id = departments.id
      WHERE surveys.id = #{@assessment.student_survey.id}
      AND submissions.submitted_at IS NOT NULL
      AND submissions.assessment_id = #{@assessment.id}
      AND answers.answer_value_type = 'LikertValue'
      GROUP BY
        submissions.assessment_id,
        questions.id,
        likert_values.chosen_option,
        locations.id,
        departments.id,
        #{demographics_table_str}
    SQL

    ActiveRecord::Base.connection.execute(query)
  end

  def aggregate_likert_na_answers!
    # Create a load of AggregatedAnswers
    query = <<~SQL.squish
      INSERT INTO aggregated_answers ( assessment_id, question_id,
        answer_value_chosen_option, location_id, department_id,
        #{demographics_str}, num_of_responses, comments )
      SELECT
        submissions.assessment_id,
        questions.id AS question_id,
        to_jsonb(likert_na_values.chosen_option) AS answer_value_value,
        locations.id AS location_id,
        departments.id AS department_id,
        #{demographics_table_str},
        COUNT(*) AS num_of_responses,
        array_agg(comment) FILTER (WHERE comment IS NOT NULL)
      FROM submissions
      JOIN student_surveys ON submissions.result_id = student_surveys.id
      JOIN answers ON submissions.id = answers.submission_id
      JOIN questions ON answers.question_id = questions.id
      JOIN likert_na_values ON answers.answer_value_id = likert_na_values.id
      JOIN sections ON questions.section_id = sections.id
      LEFT JOIN locations ON submissions.location_id = locations.id
      LEFT JOIN departments ON submissions.department_id = departments.id
      WHERE sections.survey_id = #{@assessment.student_survey.id}
      AND submissions.submitted_at IS NOT NULL
      AND submissions.assessment_id = #{@assessment.id}
      AND answers.answer_value_type = 'LikertNaValue'
      GROUP BY
        submissions.assessment_id,
        questions.id,
        likert_na_values.chosen_option,
        locations.id,
        departments.id,
        #{demographics_table_str}
    SQL

    ActiveRecord::Base.connection.execute(query)
  end

  private

  # A string comparing demographics between table 1 and table 2
  def demographics_equal_between(table_1, table_2)
    StudentSurvey.all_demographics.keys.map do |demographic|
      "#{table_1}.#{demographic} IS NOT DISTINCT FROM #{table_2}.#{demographic}"
    end.join(' AND ')
  end

  # Use to refer to all the demographics in the context of the
  # student_surveys table.
  def demographics_table_str
    @demographics_table_str =
      StudentSurvey.all_demographics.keys.map do |demographic|
        "student_surveys.#{demographic}"
      end.join(', ')
  end

  # All demographic columns with commas in between.
  def demographics_str
    @demographics_str ||= StudentSurvey.all_demographics.keys.join(', ')
  end

  # Hash of attributes to nullify on the student surveys
  def nullifying_hash
    # first nullify the student_id
    null_attributes_hash = { student_id: nil }
    # then nullify all of the demographic columns
    StudentSurvey.all_demographics.keys.each_with_object(null_attributes_hash) do |d, h|
      h[d] = nil
    end
    null_attributes_hash
  end
end
