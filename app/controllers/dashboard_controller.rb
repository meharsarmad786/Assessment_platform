class DashboardController < ApplicationController
  before_action :authenticate_user!, only: :launch_assessment

  def show
    @sections = Section.representative.order(number: :asc)
    begin
      @resources = Resource.all
    rescue Graphlient::Errors::FaradayServerError => e
      Rollbar.warn e
      @resources = []
      @resources_error = "Failed to load resources"
    end

    render 'sample' and return unless user_signed_in?

    # At some point we should generic-ize this logic
    @assessment = current_user.owner_of&.current_assessment
    @assessment_launched = @assessment&.launched

    @self_assessment_complete = current_user.self_assessments.submitted.exists?

    # This is a bit temporary; eventually this should be scoped to the
    # current user's organisation
    @self_assessments = SelfAssessment.submitted
    @self_assessment_overview = SelfAssessmentOverview.new @self_assessments

    if current_user.owner_of.present?
      @new_magic_link_url = new_magic_link_url(current_user.owner_of)
    end

  end

  # This action is still a lil' temporary; I'd like our assessments to have 
  # a state machine, but I was mid-work on the magic links when I was sorting
  # this out.
  def launch_assessment
    @assessment = current_user.owner_of&.current_assessment
    @assessment.update!(launched: true)

    redirect_to root_path
  end

end
