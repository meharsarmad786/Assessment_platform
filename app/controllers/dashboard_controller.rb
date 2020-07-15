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

    if current_user.owner_of.present?
      # At some point we should generic-ize this logic
      @assessment = current_user.owner_of&.current_assessment

      @self_assessment_launched = @assessment&.in_state? :self_assessment_launched

      if @self_assessment_launched
        organisation = @assessment.organisation
        @representatives = organisation.has_locations? && organisation.locations.first.representative
        # Fetch the locations this user has been assigned to represent, if there
        # are any.
        @self_assessment_locations = organisation.locations.where(representative: current_user)
      end

      # This is temporary, because we will want to check who's submitted the
      # self-assessments once reps can submit self-assessments too.
      @self_assessment_complete = @assessment && @assessment.self_assessments.submitted.exists?

      # This is a bit temporary; eventually this should be scoped to the
      # current user's organisation
      @self_assessments = SelfAssessment.submitted
      @self_assessment_overview = SelfAssessmentOverview.new @self_assessments

      render 'self_assessment_launched' and return if @self_assessment_launched

      @employee_assessment_launched = @assessment&.in_state? :employee_assessment_launched

      @new_magic_link_url = new_magic_link_url(current_user.owner_of)

      render 'employee_assessment_launched' and return if @employee_assessment_launched
    else
      # If the current user isn't an organisation owner, they could be a rep, or
      # an employee, or they might not have finished signing up just yet.

      @self_assessment_locations = current_user.representative_for
    end

  end

  # This action is still a lil' temporary; I'd like our assessments to have 
  # a state machine, but I was mid-work on the magic links when I was sorting
  # this out.
  def launch_employee_assessments
    @assessment = current_user.owner_of&.current_assessment
    @assessment.transition_to! :employee_assessment_launched

    redirect_to root_path
  end

end
