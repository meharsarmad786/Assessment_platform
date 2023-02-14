# Public: Helper class to use StaffSurvey or StudentSurveys interchangebly in the results views.
class SurveyResult
  def self.valid_types
    ['staff', 'student'].freeze
  end

  attr_reader :assessment

  # Public: Initializes the SurveyResult.
  #
  # survey: An instance of either StaffSurvey or StudentSurvey.
  # assessment: An instance of Assessment.
  def initialize(assessment, survey_type)
    @assessment = assessment
    @survey_type = survey_type
  end

  def survey_type
    @survey_type.to_sym
  end

  def survey
    if survey_type == :staff
      assessment.employee_survey
    elsif survey_type == :student
      assessment.student_survey
    end
  end

  def surveys
    if survey_type == :staff
      assessment.staff_surveys
    elsif survey_type == :student
      assessment.student_surveys
    end
  end

  def filterable_demographics
    klass.demographics_filterable
  end

  def all_demographics
    klass.all_demographics
  end

  def displayable_filters
    if survey_type == :staff
      StaffSurvey.filterable_demographics_by_version(survey.demographics_version)
    elsif survey_type == :student
      StudentSurvey.demographics_filterable
    end
  end

  private

  def klass
    if survey_type == :staff
      StaffSurvey
    elsif survey_type == :student
      StudentSurvey
    end
  end
end
