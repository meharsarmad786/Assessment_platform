class DemographicsData
  # A Group behaves like a Row but represents several rows as one.
  class Group
    include ComparableDemographicDatum
    attr_reader :label, :labels

    # Group configuration
    GROUPS = [
      {
        label: 'marginalised',
        demographic: 'ethnic_group',
        contains: [
          'other_arab', 'asian_or_asian_british',
          'black_african_caribbean_or_black_british', 'indigenous',
          'mixed_other'
        ]
      },
      {
        label: 'marginalised',
        demographic: 'religion',
        contains: [
          'muslim', 'hindu', 'buddhist', 'jewish', 'sikh'
        ]
      },
      {
        label: 'disabled_or_additional_needs',
        demographic: 'disability',
        contains: ['yes', 'additional_needs', 'both']
      },
      {
        label: 'parents_and_carers',
        demographic: 'parental_status',
        contains: ['carer', 'parent', 'parent_or_guardian', 'guardian']
      }
    ]

    # Take in demographics data and produce some groups
    # Data is a list of rows.
    def self.from_data(data, aggregated_answers_scope)
      arr = []
      GROUPS.map do |group_config|
        rows = data.select do |row|
          row.label_keys.any? do |label_key|
            label_value = row.get_label(label_key)
            label_key == group_config[:demographic] && group_config[:contains].include?(label_value)
          end
        end

        next unless rows.any?
        # Construct a new group
        arr << Group.new(rows, aggregated_answers_scope, group_config)
      end
      arr
    end

    def as_demographic
      { label => 'group' }
    end

    # A unique key we can use for each row in the views.
    def id
      @rows.map(&:id).join('-')
    end

    # An array of all of the translated demographic labels.
    def i18n_labels
      [i18n_label]
    end

    # A comma-separated string of the translated labels.
    def i18n_label
      I18n.t("assessments.survey_results.demographics_breakdown.#{@aggregated_answers_scope}.#{@label_key}.#{@label}")
    end

    # Param is needed in a row but is unused here.
    # Returns the raw label (before translation).
    def get_label(_label_key)
      @label
    end

    # An array of all of the label keys e.g. ['parental_status']
    def label_keys
      [@label_key]
    end

    def colour_bar_percentages
      return @colour_bar_percentages if @colour_bar_percentages
      colour_bar_percentages = {}
      [:green, :red, :amber, :grey].each do |colour|
        colour_bar_percentages[colour] = @rows.sum { |row| row.colour_bar_percentages.send(colour) } / @length
      end
      @colour_bar_percentages = OpenStruct.new colour_bar_percentages
    end

    def total
      @rows.sum { |row| row.data['total'] }
    end

    # For sorting
    #
    # I feel like there's a neater way to calculate averages.
    def top_percentage
      @top_percentage ||=
        @rows.sum(&:top_percentage) / @length
    end

    def percent_neutral
      @percent_neutral ||=
        @rows.sum(&:percent_neutral) / @length
    end

    private

    # You probably want #from_data
    def initialize(rows, aggregated_answers_scope, group_config)
      @rows = rows
      @labels = group_config[:contains]
      @label_key = group_config[:demographic]
      @label = group_config[:label]
      @aggregated_answers_scope = aggregated_answers_scope
      @length = rows.length
    end
  end
end
