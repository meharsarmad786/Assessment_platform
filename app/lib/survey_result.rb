class SurveyResult
  # Public: Returns the valid survey types for the SurveyResult class.
  #
  # Returns an array of strings.
  def self.valid_types
    ['staff', 'student'].freeze
  end

  delegate :demographics_filterable, to: :klass
  delegate :all_demographics, to: :klass

  # Public: Initializes a new SurveyResult instance.
  #
  # assessment - An instance of Assessment.
  # survey_type - A string or symbol representing the survey type, either staff or student.
  #
  # Raises an ArgumentError if the survey_type is not one of the valid types.
  #
  # Returns a new SurveyResult instance.
  def initialize(assessment, survey_type)
    unless self.class.valid_types.include?(survey_type.to_s)
      valid_types = self.class.valid_types.join(', ')
      raise ArgumentError, "Invalid survey type: #{survey_type}. Valid types are: #{valid_types}"
    end

    @assessment = assessment
    @survey_type = survey_type
  end

  # Public: Returns the survey type as a symbol.
  #
  # Returns a symbol.
  def survey_type
    @survey_type.to_sym
  end

  # Public: Returns the appropriate survey template for the current survey type.
  #
  # Returns an instance of a Survey template.
  def survey
    assessment.public_send("#{survey_type}_survey")
  end

  # Public: Returns the appropriate survey responses for the current survey type.
  #
  # Returns an array of survey response instances.
  def surveys
    assessment.public_send("#{survey_type}_surveys")
  end

  private

  attr_reader :assessment

  # Internal: Returns the appropriate survey response class for the current survey type.
  #
  # Returns the anticipated model for a survey type's responses.
  def klass
    "#{survey_type} survey".titleize.gsub(/\s+/, '').constantize
  end
end
