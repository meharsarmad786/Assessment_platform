# Handles showing the results to the student survey to the owner.
class Assessments::StudentResultsController < ApplicationController
  include HasFilterableParams
  include Assessments::ResultsConcern

  after_action :track_view_results, only: :index

  def index
    return if redirect_if_no_responses_to_surveys(@assessment.student_surveys)

    set_action_plan_variables
    set_location_and_department
    find_aggregated_answers!(aggregated_answers_scope: :student)
    set_demographics_data(demographics, aggregated_answers_scope: :student)
    find_sections!(@assessment.student_survey)
    setup_important_and_achievement_questions!(demographics, aggregated_answers_scope: :student)
    set_self_assessment_overview
  end

  private

  def demographics
    StudentSurvey.demographics_filterable
  end

  def track_view_results
    MixpanelTracker.track_view_results(current_user, 'Student survey', request.remote_ip) unless current_admin
  end
end
