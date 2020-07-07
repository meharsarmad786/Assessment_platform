class DashboardController < ApplicationController

  def show
    @sections = Section.representative.order(number: :asc)

    render 'sample' and return unless user_signed_in?

    # This is a bit temporary; eventually this should be scoped to the
    # current user's organisation
    @self_assessments = SelfAssessment.submitted
    @self_assessment_overview = SelfAssessmentOverview.new @self_assessments
    # This is super temporary, it's just a hack so that we can launch employee
    # assessments using our temporary link.
    @assessment = Assessment.first
  end
end
