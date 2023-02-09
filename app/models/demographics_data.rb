# Filters out unwanted demographics and sorts the demographic data from worst performing to best.
# Data is stored as a collection of DemographicsData::Rows
class DemographicsData
  DEMOGRAPHIC_NAMES = [
    'gender', 'religion', 'sex', 'ethnic_group', 'sexuality',
    'parental_status', 'disability', 'belief_in_equal_opportunities',
    'disability_declared', 'identifies_disability_as', 'age',
    'single_parent', 'pregnancy', 'socio_economic_status', 'age_group'
  ].freeze

  attr_reader :rows, :assessment

  # Intializes an instance of DemographicsData and returns the rows.
  def self.all(assessment, question, selected_demographics, options = {})
    filters = options[:filters] || []
    new(
      assessment: assessment,
      question: question,
      selected_demographics: selected_demographics,
      aggregated_answers_scope: options[:aggregated_answers_scope],
      location: options[:location],
      department: options[:department],
      filters: filters
    )
  end

  # Pass a demographic object, which you can get from another row by calling
  # Row#as_demographic. It's an object where the key is the demographic
  # (e.g. 'gender') and the value is the value (e.g.
  # 'matches_assignment_at_birth').
  def for_demographic(demographic)
    rows.find { |row| row.as_demographic == demographic }
  end

  # Support #each etc. on rows
  delegate_missing_to :@rows

  # NOTE: You probably want DemographicsData.all().
  # Builds an instance of DemographicsData by fetching and filtering all the
  # demographic data for an assessment and question.
  def initialize(
    assessment:,
    question:,
    selected_demographics:,
    aggregated_answers_scope:,
    location:,
    department:,
    filters:
  )
    if aggregated_answers_scope && AggregatedAnswer::SCOPES.include?(aggregated_answers_scope)
      @aggregated_answers_scope = aggregated_answers_scope
    else
      Rollbar.error('Invalid scope for AggregatedAnswer', aggregated_answers_scope)
    end

    sanitized_filters = (filters & selected_demographics.map(&:to_s)) || []
    @rows = []
    @assessment = assessment
    @question = question
    demographics = sanitized_filters.present? ? sanitized_filters : selected_demographics
    grouping_sets = sanitized_filters.present? ? filtered_groupings(demographics) : default_groupings(selected_demographics)

    return self unless aggregated_answers_present?(assessment, question)
    query = <<-SQL.squish
      WITH absolute_values AS (
        SELECT SUM(num_of_responses) FILTER (WHERE CASE
          WHEN q.reverse_score IS FALSE
          THEN answer_value_chosen_option IN ('0'::jsonb, '1'::jsonb)
          ELSE answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
        END) AS negative,
        SUM(num_of_responses) FILTER (WHERE answer_value_chosen_option = '2'::jsonb) AS neutral,
        SUM(num_of_responses) FILTER (WHERE CASE
          WHEN q.reverse_score IS FALSE
          THEN answer_value_chosen_option IN ('3'::jsonb, '4'::jsonb)
          ELSE answer_value_chosen_option IN ('0'::jsonb, '1'::jsonb)
        END) AS positive,
        SUM(num_of_responses) FILTER (WHERE answer_value_chosen_option = '5'::jsonb) AS na,
        SUM(num_of_responses) AS total, #{demographics.join(",")}
        FROM aggregated_answers
        JOIN questions q ON aggregated_answers.question_id = q.id
          WHERE question_id = #{question.id}
          AND assessment_id = #{assessment.id}
          #{"AND location_id = #{location.id}" if location.present?}
          #{"AND department_id = #{department.id}" if department.present?}
        GROUP BY
        GROUPING SETS (#{grouping_sets}))
        SELECT *,
          (1.0 * COALESCE(negative, 0)) / total AS percent_negative,
          (1.0 * COALESCE(positive, 0)) / total AS percent_positive,
          (1.0 * COALESCE(neutral, 0)) / total AS percent_neutral,
          (1.0 * COALESCE(na, 0)) / total AS percent_na,
          (1.0 * (COALESCE(neutral,0)/2 + COALESCE(positive, 0))) / total AS top_percentage

        FROM absolute_values
    SQL

    # This query has potential to take too long with multiple possible demographic combinations.
    # If we notice issues we can limit the number of filters that can be applied at once.
    all_rows = ActiveRecord::Base.connection.exec_query(query)
      .map { |r| Row.new(r.compact_blank, @aggregated_answers_scope) }

    # A side effect of grouping sets is that we end up with some data values where there is no key that
    # matches the demographic data. This code removes those data points.
    @rows = all_rows.select do |row|
      includes_key = row.data.keys.any? { |key| DEMOGRAPHIC_NAMES.include?(key) }

      includes_key && !ignored?(row) && valid_combination?(row, sanitized_filters)
    end

    # Calculate groupings if using V2 or student demographics unless there's more than 1 filter selected.
    # Groups can't handle being combined with other demographics yet.
    if calculate_groupings?(assessment, sanitized_filters)
      groups = Group.from_data @rows
      # And place them in @rows.
      @rows = (@rows + groups)
    end

    # Now, filter out any that are too small, do this after putting
    # them all together for two reasons:
    #
    # 1. Groups can be composed of smaller demographics
    # 2. Groups smaller than 6 still need to be removed
    @rows = @rows.reject { |row| row.total < Rails.configuration.minimum_granularity }

    # Finally, sort them.
    @rows.sort!
  end

  def calculate_groupings?(assessment, sanitized_filters)
    if @aggregated_answers_scope == :staff
      assessment.employee_survey.v2_demographics? && sanitized_filters.length <= 1
    elsif @aggregated_answers_scope == :student
      sanitized_filters.length <= 1
    else
      false
    end
  end

  def aggregated_answers_present?(assessment, question)
    # We can't find demographics data for a question / assessment that doesn't
    # exist
    return false unless assessment && question

    AggregatedAnswer.send(@aggregated_answers_scope)
      .where(assessment_id: assessment.id, question_id: question.id).exists?
  end

  def too_small?(row)
    row.total < Rails.configuration.minimum_granularity
  end

  # If any of the row's demographics meet one of these conditions we should ignore the whole row.
  def ignored?(row)
    # These demographic groups are ignored in results.
    ignored_keys = ['disability_declared', 'identifies_disability_as', 'belief_in_equal_opportunities']
    return true if (row.label_keys & ignored_keys).any?

    # These labels are ignored in every demographic group.
    ignored_labels = ['prefer_not_to_say', 'not_listed', 'other_other']
    return true if (row.labels & ignored_labels).any?

    # These demographic groups ignore the label - 'none'.
    ignore_none_label_for_these_keys = ['sex', 'gender', 'sexuality']
    return true if row.label_keys.any? { |key| ignore_none_label_for_these_keys.include?(key) && row.get_label(key) == 'none' }

    false
  end

  private

  # If a demographic column has null values (e.g. single_parents)
  # we need to remove rows that contain only 1 demographic type when we're filtering for a combination.
  #
  # e.g. (age + single_parents) grouping sets will return data for when age is *something* and single_parent is null.
  # We can spot these rows because the row.label_keys will be ['age'] instead of ['age', 'single_parents'].
  # We need to remove these results.
  def valid_combination?(row, filters)
    # this is not an issue unless we are filtering.
    return true unless filters.present?

    row.label_keys.length == filters.length
  end

  def default_groupings(demographics)
    demographics.map { |demographic| "(#{demographic})" }.join(',')
  end

  def filtered_groupings(filtered_demographics)
    '(' + filtered_demographics.join(',') + ')'
  end
end
