class EmployeeAssessment < Result
  belongs_to :employee

  def survey_type; :employee; end
end
