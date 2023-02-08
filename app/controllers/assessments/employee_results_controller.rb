# Handles showing the results to the employee assessment to the owner.
class Assessments::EmployeeResultsController < ApplicationController
  include HasFilterableParams
  include Assessments::ResultsConcern

  def index
    return if redirect_if_no_responses_to_surveys(@assessment.staff_surveys)
    set_action_plan_variables
    set_location_and_department
    find_aggregated_answers!(aggregated_answers_scope: :staff)
    set_demographics_data(demographics, aggregated_answers_scope: :staff)
    set_sections
    setup_important_and_achievement_questions!(demographics, aggregated_answers_scope: :staff)
    set_self_assessment_overview
  end

  private

  def demographics
    StaffSurvey.demographics_filterable
  end
end
