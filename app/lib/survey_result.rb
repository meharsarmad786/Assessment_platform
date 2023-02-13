# helper methods for the survey results module
class SurveyResult
  def self.valid_types
    ['staff', 'student'].freeze
  end

  def initialize(survey_type)
    @survey_type = survey_type
  end

  def survey_type
    @survey_type.to_sym
  end

  def survey(assessment)
    if survey_type == :staff
      assessment.employee_survey
    elsif survey_type == :student
      assessment.student_survey
    end
  end

  def filterable_demographics
    klass.demographics_filterable
  end

  def all_demographics
    klass.all_demographics
  end

  def supports_groups?
    survey_type == :staff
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
