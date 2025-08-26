class DemographicsData
  # Wrapper around row of Demographic data.
  class Row
    include ComparableDemographicDatum

    attr_reader :data

    # initialize example parameters:
    #   data:
    #     {
    #       "negative"=>121,
    #       "neutral"=>34,
    #       "positive"=>104,
    #       "total"=>259,
    #       "sex"=>0,
    #       "percent_negative"=>0.46718146718146718147e0,
    #       "percent_positive"=>0.4015444015444015444e0,
    #       "percent_neutral"=>0.13127413127413127413e0,
    #       "percent_na"=>0.0, "top_percentage"=>0.46718146718146718147e0
    #     }
    def initialize(data, survey_type)
      @data = data
      @survey_type = survey_type
    end

    # { 'age' => '20_39' }
    def as_demographic
      return @as_demographic if @as_demographic

      @as_demographic = @data.slice(*DEMOGRAPHIC_NAMES)
    end

    # A unique key we can use for each row in the views.
    def id
      arr = label_keys + labels
      arr.join(',').parameterize
    end

    # An array of all of the translated demographic labels.
    def i18n_labels
      all_labels = label_keys.map do |label_key|
        key = label_key.pluralize # 'genders'
        demo_group = demographic_group(key) # Hash
        value = @data[label_key] # 0
        demographic = demo_group.key(value) # "man"
        next unless demographic.present? # some enums were removed so some old data will not have a translation.

        I18n.t("assessments.survey_results.demographics_breakdown.#{@survey_type}.#{label_key}.#{demographic}")
      end
      all_labels.compact
    end

    # A comma-separated string of the translated labels.
    def i18n_label
      i18n_labels.join(', ')
    end

    # An array of all of the labels before translation.
    def labels
      label_keys.map { |lk| get_label(lk) }
    end

    # A comma-separated string of the labels before translation.
    def label
      labels.join(', ')
    end

    # Takes a label_key e.g. 'gender'
    # If the row contains data for that key it returns the raw label (before translation).
    def get_label(label_key)
      key = label_key.pluralize # 'genders'
      demo_group = demographic_group(key) # Hash
      value = @data[label_key] # 0
      
      # Fallback logic: if new demographic field is empty, check old field
      if value.nil?
        value = get_fallback_value(label_key)
      end
      
      demo_group.key(value) # "man"
    end

    # An array of all of the label keys e.g. ['gender', 'religion']
    def label_keys
      @data.keys.select { |key| DEMOGRAPHIC_NAMES.include?(key) }
    end

    # Fallback mapping from new demographic fields to old fields
    # when new fields are empty (for backward compatibility)
    def get_fallback_value(new_field)
      fallback_mapping = {
        'disability_experience' => 'identifies_disability_as',
        'mental_health_experience' => nil, # No old equivalent
        'neurodiversity_experience' => nil, # No old equivalent
        'lived_care_experience' => nil, # No old equivalent
        'young_carer_status' => nil, # No old equivalent
        'migration_background' => nil, # No old equivalent
        'migration_type' => nil, # No old equivalent
        'pregnancy_status' => 'pregnancy', # Maps to old pregnancy field (staff only)
        'menopause_status' => nil, # No old equivalent
        'pronouns' => nil # No old equivalent
      }
      
      old_field = fallback_mapping[new_field]
      return nil unless old_field
      
      old_value = @data[old_field]
      return nil if old_value.nil?
      
      # Handle enum value mapping for fields that changed their enum structure
      map_old_enum_value(new_field, old_field, old_value)
    end

    # Maps old enum values to new enum values for fields that changed structure
    def map_old_enum_value(new_field, old_field, old_value)
      case new_field
      when 'disability_experience'
        # Old identifies_disability_as had more values (0-8), new disability_experience uses yes/no/prefer_not_to_say
        # Map old complex disability categories to simple experience question
        case old_value
        when 0, 1 # yes, no -> keep same mapping
          old_value
        when 2 # prefer_not_to_say -> keep same  
          old_value
        when 3, 4, 5, 6, 7, 8 # old specific disability types -> map to "yes" (has experience)
          0 # yes
        else
          old_value
        end
      when 'pregnancy_status'
        # Direct mapping, pregnancy enum likely unchanged
        old_value
      else
        # No special mapping needed, use value as-is
        old_value
      end
    end

    def colour_bar_percentages
      @colour_bar_percentages ||= OpenStruct.new({
        green: percentage(@data['percent_positive']),
        red: percentage(@data['percent_negative']),
        amber: percentage(@data['percent_neutral']),
        grey: percentage(@data['percent_na'])
      })
    end

    # parameters
    #   key: e.g. 'genders'
    # returns Hash
    #   { "man"=>0, "woman"=>1, "trans_man"=>2, "trans_woman"=>3, "non_binary"=>4, "prefer_not_to_say"=>5, "matches_assignment_at_birth"=>6, "none"=>8 }
    def demographic_group(key)
      if @survey_type == :staff
        StaffSurvey.send(key)
      elsif @survey_type == :student
        StudentSurvey.send(key)
      end
    end

    def total
      @data['total']
    end

    # For sorting
    def top_percentage
      @data['top_percentage']
    end

    def percent_neutral
      @data['percent_neutral']
    end

    private

    def percentage(big_decimal)
      big_decimal.to_f * 100
    end
  end
end
