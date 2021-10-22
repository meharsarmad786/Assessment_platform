# Filters out unwanted demographics and sorts the demographic data from worst performing to best.
# Data is stored as a collection of DemographicsData::Rows
class DemographicsData
  DEMOGRAPHIC_NAMES = [
    'gender', 'religion', 'sex', 'ethnic_group', 'sexuality',
    'parental_status', 'disability', 'belief_in_equal_opportunities',
    'disability_declared', 'identifies_disability_as', 'age',
    'single_parent', 'pregnancy', 'socio_economic_status'
  ].freeze

  attr_reader :rows, :assessment

  # Intializes an instance of DemographicsData and returns the rows.
  def self.all(assessment, question, filters = [])
    new(assessment, question, filters)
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
  def initialize(assessment, question, filters)
    sanitized_filters = filters & EmployeeAssessment::ALL_DEMOGRAPHICS.map(&:to_s)

    @rows = []
    @assessment = assessment
    @question = question
    demographics = sanitized_filters.present? ? sanitized_filters : EmployeeAssessment::ALL_DEMOGRAPHICS
    grouping_sets = sanitized_filters.present? ? filtered_groupings(demographics) : default_groupings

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

    begin
      # This query has potential to take too long with multiple possible demographic combinations.
      # We want to rollbar if this is happening and we can limit the number of filters that can be applied at once.
      Timeout.timeout(10) do
        all_rows = ActiveRecord::Base.connection.exec_query(query)
          .map { |r| Row.new(r.compact_blank) }

        # A side effect of grouping sets is that we end up with some data values where there is no key that
        # matches the demographic data. This code removes those data points.
        @rows = all_rows.select do |row|
          includes_key = row.data.keys.any? { |key| DEMOGRAPHIC_NAMES.include?(key) }
          includes_key && !in_ignore_list?(row)
        end

        # We don't want to create groups if there is more than 1 filter selected. Groups can't really handle this yet.
        unless sanitized_filters.present? && sanitized_filters.length > 1
          if assessment.employee_survey.v2_demographics?
            # Calculate groupings if using V2 demographics
            groups = Group.from_data @rows
            # And place them in @rows.
            @rows = (@rows + groups)
          end
        end

        # Now sort them
        @rows.sort!

        # Now finally filter out any that are too small, do this after putting
        # them all together for two reasons:
        #
        # 1. Groups can be composed of smaller demographics
        # 2. Groups smaller than 6 still need to be removed
        @rows = @rows.reject { |row| too_small?(row) }
      end
    rescue Timeout::Error => e
      Rollbar.error e, message: 'Error: Creating demographic data took too long.'
    end
  end

  def aggregated_answers_present?(assessment, question)
    AggregatedAnswer.where(assessment_id: assessment.id, question_id: question.id).present?
  end

  def too_small?(row)
    row.total < Rails.configuration.minimum_granularity
  end

  # If any of the row's demographics meet one of these conditions we should ignore the whole row.
  def in_ignore_list?(row)
    keys = row.label_keys
    labels = row.raw_labels

    # These demographic groups are ignored in results
    ignored_keys = ['disability_declared', 'identifies_disability_as', 'belief_in_equal_opportunities']
    ignore_this_key = keys.any? { |key| ignored_keys.include?(key) }
    return true if ignore_this_key

    # These labels are ignored in every demographic group
    label_ignore_list = ['prefer_not_to_say', 'not_listed', 'other_other', 'matches_assignment_at_birth']
    ignore_this_label = (labels & label_ignore_list).any?
    return true if ignore_this_label

    # These demographic groups ignore the option 'none'
    key_demographic_list = ['sex', 'gender', 'sexuality']
    ignore_this_keys_label = keys.any? { |key| key_demographic_list.include?(key) && row.get_raw_label(key) == 'none' }
    return true if ignore_this_keys_label

    false
  end

  private

  def default_groupings
    demographics = EmployeeAssessment::ALL_DEMOGRAPHICS
    demographics.map { |demographic| "(#{demographic})" }.join(',')
  end

  def filtered_groupings(filtered_demographics)
    '(' + filtered_demographics.join(',') + ')'
  end
end
