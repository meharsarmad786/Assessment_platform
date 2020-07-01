class Representatives::ResultsController < ApplicationController
  before_action :authenticate_user!

  def index
    @self_assessments = SelfAssessment.submitted
    @self_assessment_overview = SelfAssessmentOverview.new(@self_assessments)
    @sections = Section.representative

  end

end
