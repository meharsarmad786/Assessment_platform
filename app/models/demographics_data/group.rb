class DemographicsData
  # A Group behaves like a Row but represents several rows as one.
  class Group
    include ComparableDemographicDatum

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
    def self.from_data(data)
      arr = []
      GROUPS.map do |group_config|
        rows = data.select do |row|
          row.label_keys.any? do |label_key|
            # get any row.label_keys that match group_config[:demographic]
            # and there is a matching label
            label_key == group_config[:demographic] && group_config[:contains].include?(row.raw_label(label_key))
          end
        end

        next unless rows.any?
        # Construct a new group
        # TODO: just check rows.label_keys are all the same still?
        arr << Group.new(rows, group_config[:label])
      end
      arr
    end

    def as_demographic
      { label => 'group' }
    end

    def all_display_labels
      @rows.map(&:display_label).compact
    end

    def raw_labels
      @rows.map(&:raw_labels)
    end

    # not sure what this should be for a group, not even sure it's needed for row or group..
    def raw_label(_renamethislabel_key)
      display_label
    end

    # TODO: rename once original label is gone
    def display_label
      all_display_labels.join(', ')
    end

    # TODO: are all rows label_keys the same or do I need to map?
    def label_keys
      @rows.first.label_keys
    end

    # TODO: remove once not in use
    def label
      @label
    end

    # TODO: remove once not in use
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

    # You probably want #from_data
    def initialize(rows, label)
      @rows = rows
      @label = label
      @length = rows.length
    end
  end
end
