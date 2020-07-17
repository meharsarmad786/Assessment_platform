class Assessments::SelfAssessmentResultsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!

  def index
    @self_assessments = @assessment.self_assessments.submitted
    @self_assessment_overview = SelfAssessmentOverview.new(@self_assessments)
    @locations = @assessment.organisation.locations
    @sections = Section.representative
  end

  private

  def find_organisation!
    @organisation = current_user.owner_of
    unless @organisation
      flash[:alert] = 'You must be signed in as the owner of an organisation in order to view assessment results'
      redirect_to root_path
    end
  end

  def find_assessment!
    @assessment = @organisation.assessments.find(params[:assessment_id])
    unless @assessment
      redirect_to root_path, alert: 'Assessment not found'
    end
  end
end
