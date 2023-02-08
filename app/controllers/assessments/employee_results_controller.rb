# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  include HasFilterableParams
  include Assessments::ResultsConcern

  after_action :track_view_results, only: :index

  def index
    return if redirect_if_no_responses_to_surveys(@assessment.staff_surveys)

    set_action_plan_variables
    set_location_and_department
    find_aggregated_answers!(aggregated_answers_scope: :staff)
    set_demographics_data(demographics, aggregated_answers_scope: :staff)
    find_sections!(@assessment.employee_survey)
    setup_important_and_achievement_questions!(demographics, aggregated_answers_scope: :staff)
    set_self_assessment_overview
  end

  private

  def demographics
    StaffSurvey.demographics_filterable
  end

  def track_view_results
    MixpanelTracker.track_view_results(current_user, 'Employee assessment', request.remote_ip) unless current_admin
  end
end
