# Public: A custom array class used for storing demographic information and generating choices.
class DemographicsArray < Array
  attr_reader :original_class

  # Public: Initializes a new `DemographicsArray` instance.
  #
  # original_class - The original class context in which the demographic array was defined.
  # *args - The initial elements to add to the array.
  #
  # Returns a new `DemographicsArray` instance.
  def initialize(original_class, *args)
    super(*args)
    @original_class = original_class
  end

  # Public: Returns a hash of demographics with choices and their values.
  def to_choices
    choices ||= {}

    each do |demographic|
      choices[demographic.to_s] = original_class.send(demographic.to_s.pluralize)
    end

    choices.with_indifferent_access
  end
end

module Demographics
  extend ActiveSupport::Concern

  included do
    class_attribute :demographics
    class_attribute :demographics_unfilterable
    class_attribute :demographics_optional
    self.demographics = DemographicsArray.new(self)
    self.demographics_unfilterable = DemographicsArray.new(self)
    self.demographics_optional = DemographicsArray.new(self)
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
      demographics - demographics_optional
    end

    # Returns an array of all demographics
    def all_demographics
      demographics
    end

    # Returns an array of demographics that can be filtered
    def demographics_filterable
      all_demographics - demographics_unfilterable
    end
  end
end
