class Assessments::SelfAssessmentResultsController < ApplicationController
  before_action :authenticate_user!, :find_organisation!, :find_assessment!

  def index
    @sections = Section.representative
    # Fetch the reps, not the locations, because an organisation can have
    # locations but still have only one self assessment.
    @representatives = @assessment.organisation.representatives
    @locations = @assessment.organisation.locations

    @self_assessments = @assessment.self_assessments.submitted

    if params[:locations].present?
      ids = params[:locations].map(&:to_i)
      @self_assessments = @self_assessments.includes(:submission).where(submissions: {location: ids})
    end

    @self_assessment_overview = SelfAssessmentOverview.new(@self_assessments)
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
    @assessment = @organisation.assessments.find_by(id: params[:assessment_id])
    unless @assessment
      redirect_to root_path, alert: 'Assessment not found'
    end
  end
end
