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
      key_name = label_key
      key = key_name.pluralize
      demographic = EmployeeAssessment.send(key)
      demographic.key(@data[key_name])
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
