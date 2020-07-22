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
      organisation = current_user.owner_of
      @assessment = organisation.current_assessment

      @self_assessment_launched = @assessment&.in_state? :self_assessment_launched

      @locations = organisation.locations
      @representatives = organisation.representatives

      # Fetch the locations this user has been assigned to represent, if there
      # are any.
      @self_assessment_locations = current_user.incomplete_self_assessments

      render 'self_assessment_launched' and return if @self_assessment_launched

      @self_assessment_closed = @assessment&.in_state? :self_assessment_closed
      @self_assessments = @assessment.self_assessments.submitted
      @self_assessment_overview = AssessmentOverview.new @self_assessments

      render 'self_assessment_closed' and return if @self_assessment_closed

      @employee_assessment_launched = @assessment&.in_state? :employee_assessment_launched
      @new_magic_link_url = new_magic_link_url(current_user.owner_of)
      render 'employee_assessment_launched' and return if @employee_assessment_launched

      @employee_assessment_closed = @assessment&.in_state? :employee_assessment_closed
      render 'employee_assessment_closed' and return if @employee_assessment_closed
    end

    # If the current user isn't an organisation owner, they could be a rep, or
    # an employee, or they might not have finished signing up just yet.

    @self_assessment_locations = current_user.incomplete_self_assessments
  end

end
