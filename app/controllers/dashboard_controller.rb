class DashboardController < ApplicationController
  def show
    @self_assessments_sections = Section.representative.business.order(number: :asc)
    begin
      # TODO: these could be just sample resources, or they could be a preview
      # of the actual resources for this user. Check which we want to use for
      # sample resources (e.g. for not logged-in, or not organisation-owner users)
      @resources = Resource.sample('Business')
    rescue Graphlient::Errors::FaradayServerError => e
      Rollbar.warn e
      @resources = []
      @resources_error = "Failed to load resources"
    end

    # Show a sample dashboard if the user isn't signed in
    render 'show' and return unless user_signed_in?

    # If the user isn't a rep, has no org & org assessment, then also show
    # a sample
    if current_user.representative_for.none? && current_user.owner_of&.assessments&.none?
      Rails.logger.info "[Dashboard] User signed up but no org or assessment yet, rendering show"
      render 'show'
      return
    end

    # If they're not an org owner, but they are a rep, show a 'show' dashboard
    # which lets them complete their self assessments
    if !current_user.owner_of && current_user.representative_for.any?
      Rails.logger.info "[Dashboard] User looks like a rep, rendering show"
      @self_assessment_locations = current_user.incomplete_self_assessments
      render 'representatives'
      return
    end

    # :( ... and if they're not an org owner, but they are a viewer, show a
    # dashboard which lets them view results.
    if !current_user.owner_of && current_user.viewable_organisation
      check_otp_secrets_setup! and return

      Rails.logger.info '[Dashboard] User looks like a viewer, rendering show'
      @organisation = current_user.viewable_organisation
      @assessment = @organisation.current_assessment
      @self_assessments = @assessment&.self_assessments&.submitted
      @self_assessment_overview = SelfAssessmentOverview.new(
        @self_assessments, @assessment
      )
      @show_employee_assessment = @assessment&.in_state?(
        :employee_assessment_processed
      )
      @employee_assessments_sections = Section.employee.where(
        organisation_type: @organisation.organisation_type
      ).order(number: :asc)
      @aggregated_answers = AggregatedAnswer.where(
        assessment_id: @assessment&.id
      )
      if @organisation.school?
        @resources = Resource.sample('Education')
        @self_assessments_sections = Section.representative
                                            .school.order(number: :asc)
      end
      render 'viewers' and return
    end

    # At this point, let's assume the user has an organisation...I think
    # that's safe!
    Rails.logger.info "[Dashboard] User is an organisation owner"
    @organisation = current_user.owner_of
    @assessment = @organisation&.current_assessment

    if !@organisation || !@assessment
      # User is in an invalid state; you can't be a user without an
      # organisation and assessment; they get created on sign-up
      Rollbar.error 'User in an invalid state', user: current_user
      flash.now[:alert] = 'Sorry, your account is not valid, please contact support.'
      render 'show' and return
    end

    if @assessment.in_state? :unpaid
      render 'dashboard/owners/assessment_unpaid' and return
    end

    # We already fetch some resources above for the logged-out sample, but at
    # this point we may need to fetch a different sample if the user has a school
    # type organisation.
    if @organisation.school?
      @resources = Resource.sample('Education')
      @self_assessments_sections = Section.representative.school.order(number: :asc)
    end

    @self_assessment_launched = @assessment&.in_state? :self_assessment_launched

    @locations = @organisation.locations.includes(:submissions, :representative).order(name: :asc)
    @representatives = @organisation.representatives

    if @self_assessment_launched && @representatives.any?
      # For displaying where the reps are at with filling in the assessment
      submissions = @locations.joins(:submissions).where(submissions: {result_type: 'SelfAssessment'})
      # This will double-count representatives for multiple locations.
      # That's OK!
      @unstarted_count = @locations.size - submissions.size
      @in_progress_count = submissions.where(submissions: {submitted_at: nil}).size
      @submitted_count = submissions.size - @in_progress_count
    end

    # Fetch the locations this user has been assigned to represent, if there
    # are any.
    @self_assessment_locations = current_user.incomplete_self_assessments

    render 'dashboard/owners/self_assessment_launched' and return if @self_assessment_launched

    @self_assessment_closed = @assessment&.in_state? :self_assessment_closed
    @self_assessments = @assessment.self_assessments.submitted
    @self_assessment_overview = SelfAssessmentOverview.new @self_assessments, @assessment

    render 'dashboard/owners/self_assessment_closed' and return if @self_assessment_closed

    @employee_assessment_launched = @assessment&.in_state? :employee_assessment_launched
    @employee_assessments_sections = Section.employee.where(organisation_type: @organisation.organisation_type).order(number: :asc)

    if @employee_assessment_launched
      @percentage_employees_submitted = @assessment.employee_assessments.submitted.count / @assessment.num_of_respondents.to_f
      @launch_date = @assessment.last_transition.created_at
      @new_magic_link_url = new_magic_link_url(current_user.owner_of)
    end

    render 'dashboard/owners/employee_assessment_launched' and return if @employee_assessment_launched

    @employee_assessment_closed = @assessment&.in_state? :employee_assessment_closed

    @aggregated_answers = AggregatedAnswer.where(assessment_id: @assessment.id)
    @indicator_questions_overview = IndicatorQuestionsOverview.new @assessment
    render 'dashboard/owners/employee_assessment_closed' and return if @employee_assessment_closed

    @employee_assessment_processed = @assessment&.in_state? :employee_assessment_processed
    render 'dashboard/owners/employee_assessment_processed' and return if @employee_assessment_processed
  end

  private

  def check_otp_secrets_setup!
    if current_user.viewable_organisation_id &&
       current_user.otp_enabled &&
       current_user.last_otp_at.nil?

      redirect_to new_otp_secret_path
    end
  end
end
