class DemographicsData
  # Wrapper around row of Demographic data.
  class Row
    include ComparableDemographicDatum

    attr_reader :data

    def initialize(data)
      @data = data
    end

    def as_demographic
      return @as_demographic if @as_demographic

      @as_demographic = @data.slice(*DEMOGRAPHIC_NAMES)
    end

    # Function to return the label of a row.
    def label
      key_name = label_key # 'gender'
      key = key_name.pluralize # 'genders'
      demographic_group = EmployeeAssessment.send(key) # {"man"=>0, "woman"=>1, "trans_man"=>2, "trans_woman"=>3, "non_binary"=>4, "prefer_not_to_say"=>5, "matches_assignment_at_birth"=>6, "none"=>8}
      value = @data[key_name] # 0
      demographic = demographic_group.key(value) # "man"
      I18n.t("assessments.employee_results.demographics_breakdown.labels.#{key_name}.#{demographic}")
      demographic
    end

    def label_key
      @data.keys.select { |key| DEMOGRAPHIC_NAMES.include?(key) }.first
    end

    def colour_bar_percentages
      @colour_bar_percentages ||= OpenStruct.new({
        green: percentage(@data['percent_positive']),
        red: percentage(@data['percent_negative']),
        amber: percentage(@data['percent_neutral']),
        grey: percentage(@data['percent_na'])
      })
    end

    # For sorting
    def top_percentage
      @data['top_percentage']
    end

    def percent_neutral
      @data['percent_neutral']
    end

    def total
      @data['total']
    end

    private

    def percentage(big_decimal)
      big_decimal.to_f * 100
    end
  end
end
