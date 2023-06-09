class DashboardController < ApplicationController
  def show
    # sections for sample
    most_recent_survey = Survey.representative.order(created_at: :desc).first
    @self_assessments_sections = if most_recent_survey
      most_recent_survey.sections.order(number: :asc)
    else
      Section.none
    end
    begin
      # TODO: these could be just sample resources, or they could be a preview
      # of the actual resources for this user. Check which we want to use for
      # sample resources (e.g. for not logged-in, or not organisation-owner users)
      @resources = Resource.sample('Education')
    rescue Graphlient::Errors::FaradayServerError, Graphlient::Errors::ConnectionFailedError => e
      Rollbar.warn e
      @resources = []
    end

    # Show a sample dashboard if the user isn't signed in
    render 'show' and return unless user_signed_in?

    # If the user isn't a rep, has no org & org assessment, then also show
    # a sample
    if current_user.representative_for.none? && current_user.owner_of&.assessments&.none?
      Rails.logger.info '[Dashboard] User signed up but no org or assessment yet, rendering show'
      render 'show'
      return
    end

    # If they're not an org owner, but they are a rep, show a 'show' dashboard
    # which lets them complete their self assessments
    if current_user.non_owner_rep?
      @organisation = current_user.organisation
      # Orient ourselves around the most recent assessment the champion is
      # a champion for.
      @assessment = Assessment
        .where(organisation: @organisation)
        .joins(:locations)
        .where(locations: { id: current_user.representative_for })
        .order('assessments.created_at DESC')
        .first
      @new_library_magic_link = new_library_magic_link_url(@organisation)

      if @assessment.in_state? :employee_assessment_processed
        @self_assessments = @assessment.self_assessments.submitted.where(user: current_user)
        @self_assessment_overview = SelfAssessmentOverview.new @self_assessments, @assessment
        @self_assessments_sections = @assessment.representative_survey.sections.order(number: :asc)

        load_employee_assessment_sections!
        load_employee_assessment_results!

        # We only need to show the student survey widget if the organisation has purchased them
        # and only once staff surveys are completed (:employee_assessment_processed)
        load_student_surveys! if @organisation.student_surveys_enabled?
        # Load the necessary data for student results if the survey has been launched
        load_student_survey_sections! if @organisation.student_surveys_enabled? && @assessment.student_surveys_launched?

        render 'dashboard/representatives/employee_assessment_processed'
        return
      end

      if current_user.incomplete_self_assessments.empty?
        @self_assessments = @assessment.self_assessments.submitted.where(user: current_user)
        @self_assessment_overview = SelfAssessmentOverview.new @self_assessments, @assessment
        @self_assessments_sections = @assessment.representative_survey.sections.order(number: :asc)

        render 'dashboard/representatives/self_assessment_complete'
        return
      end

      @self_assessment_locations = current_user.incomplete_self_assessments
      if @self_assessment_locations.any?
        Rails.logger.info '[Dashboard] User looks like a rep and has assessments to complete, rendering show'
        render 'dashboard/representatives/self_assessment_launched'
        return
      end # This will fall through to viewer, below.
    end

    # ...and if they're not an org owner, but they are a viewer, show a
    # dashboard which lets them view results.
    if !current_user.owner_of && current_user.viewable_organisation
      Rails.logger.info '[Dashboard] User looks like a viewer, rendering show'
      @organisation = current_user.viewable_organisation
      @assessment = @organisation.current_assessment

      load_employee_assessment_sections!
      begin
        load_education_data!
      rescue Graphlient::Errors::ConnectionFailedError
        @resources = []
      end

      unless @assessment
        flash.now[:alert] = "Sorry, there's no assessment to view yet"
        render 'viewers'
        return
      end

      load_self_assessment_results!
      load_employee_assessment_results!

      render 'viewers' and return
    end

    # At this point, let's assume the user has an organisation...I think
    # that's safe!
    Rails.logger.info '[Dashboard] User is an organisation owner'
    @organisation = current_user.owner_of
    @assessment = @organisation&.current_assessment

    if !@organisation || !@assessment
      # User is in an invalid state; you can't be a user without an
      # organisation and assessment; they get created on sign-up
      handle_invalid_state!
      return
    end

    @new_library_magic_link = new_library_magic_link_url(@organisation)

    if @assessment.in_state? :unpaid
      render 'dashboard/owners/assessment_unpaid' and return
    end

    begin
      # We already fetch some resources above for the logged-out sample, but at
      # this point we may need to fetch a different sample if the user has a school
      # type organisation.
      load_education_data!
    rescue Graphlient::Errors::ConnectionFailedError
      @resources = []
    end

    # Handle showing the correct widgets based on the state of the assessment.
    # Each method below that matches a state will load the correct variables for the widgets
    # that we need to display at that point in the assessment.
    # Each one renders a view that in turn will render the correct widget partials.
    if respond_to?(@assessment.current_state, true)
      send(@assessment.current_state)
    end

    # Fall back on rendering show. I think the only remaining state is an
    # assessment that hasn't finished being set up yet.
  end

  private

  def self_assessment_launched
    # Load in locations & reps for this organisation.
    @locations = @organisation.assessments.order(created_at: :asc).last.locations.includes(:submissions, :representative).order(name: :asc)
    @representatives = @organisation.assessments.order(created_at: :asc).last.representatives

    if @representatives.any?
      # For displaying where the reps are at with filling in the assessment
      submissions = @locations.joins(:submissions).where(submissions: { result_type: 'SelfAssessment' })
      # This will double-count representatives for multiple locations.
      # That's OK!
      @unstarted_count = @locations.size - submissions.size
      @in_progress_count = submissions.where(submissions: { submitted_at: nil }).size
      @submitted_count = submissions.size - @in_progress_count
    end

    # Fetch the locations this user has been assigned to represent, if there
    # are any.
    @self_assessment_locations = current_user.incomplete_self_assessments

    render 'dashboard/owners/self_assessment_launched'
  end

  def self_assessment_closed
    load_self_assessment_results!

    render 'dashboard/owners/self_assessment_closed'
  end

  def employee_assessment_launched
    load_self_assessment_results!
    load_employee_assessment_sections!
    @percentage_submitted = @assessment.staff_surveys.submitted.count / @assessment.num_of_respondents.to_f

    @launch_date = @assessment.last_transition.created_at
    @new_magic_link_url = new_magic_link_url(current_user.owner_of)

    @departments = @assessment.departments

    @locations = @assessment.locations

    render 'dashboard/owners/employee_assessment_launched'
  end

  def employee_assessment_closed
    load_self_assessment_results!
    load_employee_assessment_sections!

    render 'dashboard/owners/employee_assessment_closed'
  end

  def employee_assessment_processed
    load_self_assessment_results!
    load_employee_assessment_sections!
    load_employee_assessment_results!

    # We only need to show the student survey widget if the organisation has purchased them
    # and only once staff surveys are completed (:employee_assessment_processed)
    load_student_surveys! if @organisation.student_surveys_enabled?
    # Load the necessary data for student results if the survey has been launched
    load_student_survey_sections! if @organisation.student_surveys_enabled? && @assessment.student_surveys_launched?

    render 'dashboard/owners/employee_assessment_processed'
  end

  def load_student_surveys!
    number_submitted_surveys = @assessment.student_surveys.submitted.count
    total_number_students = @assessment.students_on_role
    # students_on_role is not a required field. In theory students_on_role will always
    # have a value because an admin will fill it in when they enable student surveys for an organisation.
    # At the time of writing students_on_role can still be nil so I'm handling it.
    # In the view if this is nil then we don't show the completion rate.
    @percentage_submitted = total_number_students.nil? ? nil : number_submitted_surveys / total_number_students.to_f
    @launch_date = @assessment.student_survey_launched_at

    # if the current user is a rep then we need to generate a link for each of their locations
    # and send the location_id as a query param
    @locations = current_user.representative_for
    # Filter any locations that aren't part of the current assessment; for
    # example if they are a rep for last year's assessment but not this
    # year's.
    @locations &= @assessment.locations
  end

  def load_employee_assessment_sections!
    # scope sections to the assessment survey
    if @assessment.present?
      @employee_assessments_sections = Section.employee.joins(:survey)
        .where(survey: { id: @assessment.employee_survey })
        .order(number: :asc)
    else
      most_recent_survey = Survey.employee
        .order(created_at: :desc).first
      @employee_assessments_sections = if most_recent_survey
        most_recent_survey.sections.order(number: :asc)
      else
        Section.none
      end
    end
  end

  def load_student_survey_sections!
    # scope sections to the assessment survey
    if @assessment.present?
      @student_survey_sections = Section.student.joins(:survey)
        .where(survey: { id: @assessment.student_survey })
        .order(number: :asc)
    else
      most_recent_survey = Survey.student
        .order(created_at: :desc).first
      @student_survey_sections = if most_recent_survey
        most_recent_survey.sections.order(number: :asc)
      else
        Section.none
      end
    end
  end

  def load_self_assessment_results!
    @self_assessments = @assessment.self_assessments.submitted
    @self_assessment_overview = SelfAssessmentOverview.new @self_assessments, @assessment
    # Overload the sample sections with the real ones for this assessment
    @self_assessments_sections = @assessment.representative_survey.sections.order(number: :asc)
  end

  def load_employee_assessment_results!
    @aggregated_answers = AggregatedAnswer.staff.where(assessment_id: @assessment.id)
  end

  def handle_invalid_state!
    Rollbar.error 'User in an invalid state', user: current_user
    flash.now[:alert] = 'Sorry, your account is not valid, please contact support.'
    render 'show'
  end

  def load_education_data!
    @resources = Resource.sample('Education')
    # scope sections to the assessment survey
    most_recent_survey = Survey.representative
      .order(created_at: :desc).first

    # Safety check; especially in tests we don't always have a survey
    # ready to go.
    @self_assessments_sections = most_recent_survey ? most_recent_survey.sections.order(number: :asc) : Section.none
  end
end
