class DashboardController < ApplicationController

  def show
    if current_user
      @self_assessments = SelfAssessment.submitted
      @self_assessment_overview = SelfAssessmentOverview.new @self_assessments
    end
    @sections = Section.representative.order(number: :asc)
  end
end
