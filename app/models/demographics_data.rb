# Filters out unwanted demographics and sorts the demographic data from worst performing to best.
# Data is stored as a collection of DemographicsData::Rows
class DemographicsData
  # Wrapper around row of Demographic data.
  class Row
    attr_reader :data

    def initialize(data)
      @data = data
    end

    # Return this row's demographics as an object. You can use this to see
    # if two rows represent the same demographics, for example.
    # {"gender": "man", "parent_carer": "no"}
    def as_demographic
      return @as_demographic if @as_demographic

      @as_demographic = @data.slice(*DEMOGRAPHIC_NAMES)
    end

    # Function to return the label of a row.
    def label
      key_name = label_key
      key = key_name.pluralize
      demographic = EmployeeAssessment.send(key)
      demographic.key(@data[key_name])
    end

    def label_key
      @data.keys.select { |key| DEMOGRAPHIC_NAMES.include?(key) }.first
    end

    def colour_bar_percentages
      OpenStruct.new({
        green: percentage(@data['percent_positive']),
        red: percentage(@data['percent_negative']),
        amber: percentage(@data['percent_neutral']),
        grey: percentage(@data['percent_na'])
      })
    end

    private

    def percentage(big_decimal)
      (big_decimal.to_f * 100).round
    end
  end

  DEMOGRAPHIC_NAMES = [
    'gender', 'religion', 'sex', 'ethnic_group', 'sexuality',
    'parental_status', 'disability', 'belief_in_equal_opportunities',
    'disability_declared', 'identifies_disability_as', 'age',
    'single_parent', 'pregnancy', 'socio_economic_status'
  ].freeze

  attr_reader :rows, :assessment

  # Intializes an instance of DemographicsData and returns the rows.
  def self.all(assessment:, question:)
    new(assessment, question)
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

  # NOTE: You probably wamt DemographicsData.all().
  # Builds an instance of DemographicsData by fetching and filtering all the
  # demographic data for an assessment and question.
  def initialize(assessment, question)
    @rows = []
    @assessment = assessment
    @question = question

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
        SUM(num_of_responses) AS total,
          gender,
          religion,
          sex,
          ethnic_group,
          sexuality,
          parental_status,
          disability,
          belief_in_equal_opportunities,
          disability_declared,
          identifies_disability_as,
          age,
          single_parent,
          pregnancy,
          socio_economic_status
        FROM aggregated_answers
        JOIN questions q ON aggregated_answers.question_id = q.id
          WHERE question_id = #{question.id}
          AND assessment_id = #{assessment.id}
        GROUP BY
        GROUPING SETS (
          (gender), (religion), (sex), (ethnic_group), (sexuality), (parental_status), (disability),
          (belief_in_equal_opportunities), (disability_declared),
          (identifies_disability_as), (age), (single_parent), (pregnancy), (socio_economic_status)))
        SELECT *,
          (1.0 * COALESCE(negative, 0)) / total AS percent_negative,
          (1.0 * COALESCE(positive, 0)) / total AS percent_positive,
          (1.0 * COALESCE(neutral, 0)) / total AS percent_neutral,
          (1.0 * COALESCE(na, 0)) / total AS percent_na,
          (1.0 * (COALESCE(neutral,0)/2 + COALESCE(positive, 0))) / total AS top_percentage

        FROM absolute_values
        ORDER BY top_percentage ASC, percent_neutral ASC
    SQL
    all_rows = ActiveRecord::Base.connection.exec_query(query)
      .map { |r| Row.new(r.compact_blank) }

    # A side effect of grouping sets is that we end up with some data values where there is no key that
    # matches the demographic data. This code removes those data points.
    @rows = all_rows.select do |row|
      row_data = row.data
      includes_key = row_data.keys.any? { |key| DEMOGRAPHIC_NAMES.include?(key) }
      includes_key && !in_ignore_list?(row)
    end

    # Calculate groupings
    groups = Group.from_data @rows

    # And place them in @rows.
    # TODO: Given that @rows is already _mostly_ sorted, it'd be swell if we
    # could do some kind of sorted insertion here rather than concatenating
    # and sorting. But I don't want to get hung up on premature optimisation
    # right now.
    #
    # I guess we could also not bother sorting in SQL.
    @rows = (@rows + groups).sort

    # Now finally filter out any that are too small, do this after putting
    # them all together for two reasons:
    #
    # 1. Groups can be composed of smaller demographics
    # 2. Groups smaller than 6 still need to be removed
    @rows = @rows.reject { |row| too_small?(row) }
  end

  def aggregated_answers_present?(assessment, question)
    AggregatedAnswer.where(assessment_id: assessment.id, question_id: question.id).present?
  end

  def too_small?(row)
    row.total < Rails.configuration.minimum_granularity
  end

  def in_ignore_list?(row)
    # These demographic groups are ignored in results
    ignored_keys = ['disability_declared', 'identifies_disability_as', 'belief_in_equal_opportunities']
    ignore_this_keys = row.data.keys.any? { |key| ignored_keys.include?(key) }
    return true if ignore_this_keys

    # These labels are ignored in every demographic group
    label_ignore_list = ['prefer_not_to_say', 'not_listed', 'other_other', 'matches_assignment_at_birth']
    ignore_this_label = label_ignore_list.include?(row.label)
    return true if ignore_this_label

    # These demographic groups ignore the option 'none'
    key_demographic_list = ['sex', 'gender', 'sexuality']
    ignore_this_keys_label = (row.data.keys.any? { |key| key_demographic_list.include?(key) } && row.label == 'none')
    return true if ignore_this_keys_label

    false
  end
end
