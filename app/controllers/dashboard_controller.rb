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
      @self_assessment_complete = @assessment&.self_assessment_complete?

      @locations = organisation.locations.includes(:submissions, :representative).order(name: :asc)
      @representatives = organisation.representatives

      if @self_assessment_launched && @representatives.any?
        # For displaying where the reps are at with filling in the assessment
        submissions = @locations.joins(:submissions).where(submissions: {result_type: 'SelfAssessment'})
        # This will double-count representatives for multiple locations. 
        # That's OK!
        @unstarted_count = @locations.size - submissions.size
        @in_progress_count = submissions.where(submissions: {submitted_at: nil}).size
        @submitted_count = submissions.size - @in_progress_count
      end

      # Fetch the locations this user has been assigned to represent, if there
      # are any.
      @self_assessment_locations = current_user.incomplete_self_assessments

      @self_assessments = @assessment.self_assessments.submitted
      @self_assessment_overview = AssessmentOverview.new @self_assessments

      render 'self_assessment_launched' and return if @self_assessment_launched

      @employee_assessment_launched = @assessment&.in_state? :employee_assessment_launched

      @new_magic_link_url = new_magic_link_url(current_user.owner_of)

      render 'employee_assessment_launched' and return if @employee_assessment_launched
    end

    # If the current user isn't an organisation owner, they could be a rep, or
    # an employee, or they might not have finished signing up just yet.

    @self_assessment_locations = current_user.incomplete_self_assessments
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
