module Demographics
  extend ActiveSupport::Concern

  included do
    class_attribute :demographics
    class_attribute :demographics_unfilterable
    class_attribute :demographics_optional
    class_attribute :demographics_deprecated
    self.demographics = {}
    self.demographics_unfilterable = []
    self.demographics_optional = []
    self.demographics_deprecated = {}
  end

  class_methods do
    # Define a new demographic enum with the given name and values.
    #
    # The +name+ argument is the name of the enum and the +values+ argument
    # is a hash where the keys are the enum keys and the values are the
    # corresponding integer values.
    #
    # Example:
    #   demographic_enum :sex, { man: 0, woman: 1 }
    #
    # This will define an enum with the name :sex and the keys :man and :woman
    # with the corresponding values 0 and 1 respectively.
    #
    # See https://github.com/rails/rails/blob/6-1-stable/activerecord/lib/active_record/enum.rb#L158
    def demographic_enum(definitions)
      # Get the name of the enum.
      name = definitions.keys.first

      # Get the hash of demographic choices.
      choices = definitions.values.first

      # Set the demographics without any deprecated choices.
      demographics[name] = choices.reject { |key| key.to_s.match(/^_/) }.with_indifferent_access

      # Set the demographics that have been deprecated.
      demographics_deprecated[name] = choices.reject { |key| key.to_s.match(/^_/).nil? }.transform_keys { |key| key.to_s.sub(/^_/, '').to_sym }.with_indifferent_access

      # Smooth-over the deprecation underscore on any deprecated choices.
      definitions[name].transform_keys! { |key| key.to_s.sub(/^_/, '').to_sym }

      # Define the enum including the deprecated choices without underscores.
      enum(definitions)
    end

    # Add an array of demographics that should not be filterable
    #
    # Example:
    #   demographics_unfilterable! :age, :religion
    #
    # This will mark the :age and :religion demographics as unfilterable
    def demographics_unfilterable!(*demographics_unfilterable)
      self.demographics_unfilterable = demographics_unfilterable.flatten
    end

    # Add an array of demographics that are considered to be optional
    #
    # Example:
    #   demographics_optional! :age, :religion
    #
    # This will mark the :age and :religion demographics as optional
    def demographics_optional!(*demographics_optional)
      self.demographics_optional = demographics_optional.flatten
    end

    # Returns an array of the demographics that are required
    def demographics_required
      demographics.slice(*(demographics.keys - demographics_optional))
    end

    # Returns an array of all demographics
    def all_demographics
      demographics
    end

    # Returns an array of demographics that can be filtered
    def demographics_filterable
      all_demographics.slice(*(all_demographics.keys - demographics_unfilterable))
    end
  end
end
