class DemographicsData
  # A Group behaves like a Row but represents several rows as one.
  class Group
    include ComparableDemographicDatum

    # Group configuration
    GROUPS = [
      {
        label: 'variant_identities',
        demographic: 'gender',
        contains: ['non_binary', 'variant_identity']
      },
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
        label: 'marginalisaed',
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
        # TODO: Awaiting a final label for this as this
        # clashes with the non-grouped label.
        #
        # Don't leave it as LGBQ if you also have a non-group called LGBQ,
        # otherwise it's harder to test because you get id/class clashes
        label: 'lgbq_all',
        demographic: 'sexuality',
        contains: ['lgbq', 'not_listed']
      },
      {
        label: 'parents_and_carers',
        demographic: 'parental_status',
        contains: ['carer', 'parent', 'parent_or_guardian', 'guardian']
      }
    ]

    attr_reader :label

    # Take in demographics data and produce some groups
    def self.from_data(data)
      arr = []
      GROUPS.map do |group_config|
        # Find the relevant data
        rows = data.select do |row|
          row.label_key == group_config[:demographic] && group_config[:contains].include?(row.label)
        end
        next unless rows.any?
        # Construct a new group
        arr << Group.new(rows, group_config[:label])
      end
      arr
    end

    def as_demographic
      { label => 'group' }
    end

    def label_key
      # The label key is the same for all rows, so just pick one of them.
      @rows.first.label_key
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

    # You probably want #from_demographics_data
    def initialize(rows, label)
      @rows = rows
      @label = label
      @length = rows.length
    end
  end
end
