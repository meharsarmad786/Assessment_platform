class SelfAssessment < Result
  def survey_type; :representative; end

  scope :submitted, -> { 
    joins(:submission).
    where.not(submissions: {submitted_at: nil})
  }
end
