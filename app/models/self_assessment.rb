class SelfAssessment < Result
  belongs_to :user

  def survey_type; :representative; end

end
