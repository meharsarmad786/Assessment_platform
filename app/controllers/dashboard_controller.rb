class DashboardController < ApplicationController

  def show
    if current_user
      # This is a bit temporary; eventually this should be scoped to the
      # current user's organisation
      @self_assessments = SelfAssessment.submitted
      @self_assessment_overview = SelfAssessmentOverview.new @self_assessments
      # This is super temporary, it's just a hack so that we can launch employee
      # assessments using our temporary link.
      @assessment = Assessment.first
    end

    @sections = Section.representative.order(number: :asc)
    @resources = Resource.all
  end

end
