class DemographicsData
  def self.colour_bar_percentages(data)
    OpenStruct.new({
      green: self.percentage(data['percent_positive']),
      red: self.percentage(data['percent_negative']),
      amber: self.percentage(data['percent_neutral']),
      grey: self.percentage(data['percent_na'])
    })
  end

  def self.label(data)
    key_name = data.keys.select {|key| self.demographic_names.include?(key) }.first
    key = key_name.pluralize
    demographic = EmployeeAssessment.send(key)
    demographic.key(data[key_name])
  end

  def self.label_key(data)
    data.keys.select {|key| self.demographic_names.include?(key) }.first
  end

  def self.aggregated_answers_present?(assessment:, question:)
    AggregatedAnswer.where(assessment_id: assessment.id, question_id: question.id).present?
  end

  def self.top_3_for(assessment:, question:)
    self.all(assessment: assessment, question: question).take 3
  end

  def self.bottom_3_for(assessment:, question:)
    self.all(assessment: assessment, question: question).last 3
  end

  def self.all(assessment:, question:)
    return [] unless AggregatedAnswer.where(assessment_id: assessment.id, question_id: question.id).present?
    # can we have default 0 for negative & positive so there is always a percent_negative value?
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
          additional_needs,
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
          (belief_in_equal_opportunities), (additional_needs), (disability_declared),
          (identifies_disability_as), (age), (single_parent), (pregnancy), (socio_economic_status)))
        SELECT *,
          (1.0 * COALESCE(negative, 0)) / total AS percent_negative,
          (1.0 * COALESCE(positive, 0)) / total AS percent_positive,
          (1.0 * COALESCE(neutral, 0)) / total AS percent_neutral,
          (1.0 * COALESCE(na, 0)) / total AS percent_na,
          (1.0 * (COALESCE(neutral,0)/2 + COALESCE(negative, 0))) / total AS percent_negativeish,
          (1.0 * (COALESCE(neutral,0)/2 + COALESCE(positive, 0))) / total AS percent_positiveish

        FROM absolute_values
        ORDER BY percent_positiveish ASC, percent_neutral ASC
    SQL
    data = ActiveRecord::Base.connection.exec_query(query)

    all_data = data.map { |d| d.compact_blank }

    # A side effect of grouping sets is that we end up with some data values where there is no key that
    # matches the demographic data. This code removes those data points.
    filtered_data = []
    all_data.each do |data|
      includes_key = data.keys.any? { |key| self.demographic_names.include?(key) }

      filtered_data << data if includes_key && !self.in_ignore_list?(data)
    end

    filtered_data
  end

  def self.demographic_names
    [
      'gender', 'religion', 'sex', 'ethnic_group', 'sexuality', 'parental_status', 'disability',
      'belief_in_equal_opportunities', 'additional_needs', 'disability_declared',
      'identifies_disability_as', 'age', 'single_parent', 'pregnancy', 'socio_economic_status'
    ]
  end

  def self.in_ignore_list?(data)
    # if the total is below 6, the demographic group is not shown in results.
    total_less_than_6 = data['total'] < Rails.configuration.minimum_granularity
    return true if total_less_than_6

    # These demographic groups are ignored in results
    ignored_keys = [ 'disability_declared', 'identifies_disability_as', 'belief_in_equal_opportunities' ]
    ignore_this_keys = data.keys.any? { |key| ignored_keys.include?(key) }
    return true if ignore_this_keys

    # These labels are ignored in every demographic group
    label_ignore_list = [ 'prefer_not_to_say', 'not_listed', 'other_other', 'matches_assignment_at_birth' ]
    ignore_this_label = label_ignore_list.include?(self.label(data))
    return true if ignore_this_label

    # These demographic groups ignore the option 'none'
    key_demographic_list = ['sex', 'gender', 'sexuality']
    ignore_this_keys_label = (data.keys.any? { |key| key_demographic_list.include?(key) } && self.label(data) == 'none')
    return true if ignore_this_keys_label

    false
  end

  def self.percentage(big_decimal)
    big_decimal.to_f * 100
  end
end
