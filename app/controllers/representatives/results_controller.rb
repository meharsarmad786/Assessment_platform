class Representatives::ResultsController < ApplicationController
  before_action :authenticate_user!

  def index
    # This is a bit temporary; eventually this should be scoped to the
    # current user's organisation
    @self_assessments = SelfAssessment.submitted

    @self_assessment_overview = SelfAssessmentOverview.new(@self_assessments)

    @sections = Section.representative

  end

end
