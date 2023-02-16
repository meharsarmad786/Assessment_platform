module Demographics
  extend ActiveSupport::Concern

  included do
    class_attribute :demographics
    class_attribute :demographics_unfilterable
    self.demographics = []
    self.demographics_unfilterable = []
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
      name = definitions.keys.first
      demographics << name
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

    # Returns an array of all demographics
    def all_demographics
      demographics
    end

    # Returns a hash of all demographics with choices and their values
    def all_demographics_with_choices
      choices ||= {}

      all_demographics.each do |demographic|
        choices[demographic.to_s] = send(demographic.to_s.pluralize)
      end

      choices.with_indifferent_access
    end

    # Returns an array of demographics that can be filtered
    def demographics_filterable
      all_demographics - demographics_unfilterable
    end

    # Returns a hash of all demographics that can be filtered with choices and their values
    def demographics_filterable_with_choices
      choices ||= {}

      demographics_filterable.each do |demographic|
        choices[demographic.to_s] = send(demographic.to_s.pluralize)
      end

      choices.with_indifferent_access
    end
  end
end
