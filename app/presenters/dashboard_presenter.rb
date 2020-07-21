class DashboardPresenter

  def initialize(assessment)
    @assessment = assessment
  end

  def location_self_assessment_widgets
    current_user.incomplete_self_assessments
  end

  def results
  end
end
