class DemographicsData
  # A Group behaves like a Row but represents several rows as one.
  class Group
    attr_reader :label

    # Take in demographics data and produce some groups
    def self.from_demographics_data(rows)
    end

    def label_key
      # The label key is the same for all rows, so just pick one of them.
      @rows.first.label_key
    end

    def colour_bar_percentages
      return @colour_bar_percentages if @colour_bar_percentages
      colour_bar_percentages = {}
      [:green, :red, :amber, :grey].each do |colour|
        colour_bar_percentages[colour] = @rows.map { |row| row.colour_bar_percentages.send(colour) }.sum / @length
      end
    end

    private

    # You probably want #from_demographics_data
    def initialize(rows, label)
      @rows = rows
      @label = label
      @length = rows.length
    end
  end
end
