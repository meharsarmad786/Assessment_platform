# Public: Provides a set of helper methods for working with demographic data.
# None of the accessors include the deprecated demographics besides the demographics_deprecated accessor.
module Demographics
  extend ActiveSupport::Concern

  included do
    # Public: Class-level attributes for demographics data.
    class_attribute :demographics, default: {}
    class_attribute :demographics_unfilterable, default: []
    class_attribute :demographics_optional, default: []
    class_attribute :demographics_deprecated, default: {}
  end

  class_methods do
    # Public: Define a new demographic enum with the given name and values.
    #
    # definitions - The Hash defining the name and values of the demographic enum.
    #
    # Examples
    #
    #   demographic_enum sex: { man: 0, woman: 1 }
    #   # This will define an enum with the name :sex and the keys :man and :woman
    #   # with the corresponding values 0 and 1 respectively.
    #
    # Returns the updated Hash of demographics.
    def demographic_enum(definitions)
      name, choices = definitions.first

      self.demographics = demographics.merge(name => demographics_active_choices(choices).with_indifferent_access)
      self.demographics_deprecated = demographics_deprecated.merge(name => demographics_deprecated_choices(choices).with_indifferent_access)

      definitions[name].transform_keys! { |key| key.to_s.sub(/^_/, '').to_sym }

      enum(definitions)
    end

    # Public: Add an array of demographics that should not be filterable.
    #
    # demographics_unfilterable - The Array of demographics to be marked as unfilterable.
    #
    # Examples
    #
    #   demographics_unfilterable! :age, :religion
    #   # This will mark the :age and :religion demographics as unfilterable.
    #
    # Returns the updated Array of unfilterable demographics.
    def demographics_unfilterable!(*demographics_unfilterable)
      self.demographics_unfilterable = demographics_unfilterable.flatten
    end

    # Public: Add an array of demographics that are considered to be optional.
    #
    # demographics_optional - The Array of demographics to be marked as optional.
    #
    # Examples
    #
    #   demographics_optional! :age, :religion
    #   # This will mark the :age and :religion demographics as optional.
    #
    # Returns the updated Array of optional demographics.
    def demographics_optional!(*demographics_optional)
      self.demographics_optional = demographics_optional.flatten
    end

    # Public: Returns the list of demographics that should not be filterable.
    # This does not include deprecated demographics.
    #
    # Returns a Hash of the required demographics, where the keys are the demographic names and the values are the corresponding values.
    def demographics_required
      demographics.except(*demographics_optional)
    end

    # Public: Returns the list of all demographics, excluding deprecated ones.
    #
    # Returns a Hash of all demographics.
    def all_demographics
      demographics
    end

    # Public: Returns the list of filterable demographics.
    #
    # Returns a Hash of demographics that can be filtered.
    def demographics_filterable
      all_demographics.except(*demographics_unfilterable)
    end

    private

    # Internal: Filters out deprecated demographic choices
    #
    # choices - The Hash of demographic choices.
    #
    # Returns a Hash of demographic choices that are not deprecated.
    def demographics_active_choices(choices)
      choices.reject { |key| key.to_s.match?(/^_/) }
    end

    # Internal: Filters out non-deprecated demographic choices.
    #
    # choices - The Hash of demographic choices.
    #
    # Returns a Hash of demographic choices that are deprecated.
    def demographics_deprecated_choices(choices)
      choices.select { |key| key.to_s.match?(/^_/) }
        # Strip the leading underscores that were only intended for internal use.
        .transform_keys { |key| key.to_s.sub(/^_/, '').to_sym }
    end
  end
end
