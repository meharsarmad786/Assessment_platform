# Handles showing the results to the student survey to the owner.
class Assessments::StudentResultsController < ApplicationController
  include HasFilterableParams
  include Assessments::ResultsConcern

  def index
    return if redirect_if_no_responses_to_surveys(@assessment.student_surveys)
    set_action_plan_variables
    set_location_and_department
    find_aggregated_answers!(aggregated_answers_scope: :student)
    set_demographics_data(demographics, aggregated_answers_scope: :student)
    set_sections
    setup_important_and_achievement_questions!(demographics, aggregated_answers_scope: :student)
    set_self_assessment_overview
  end

  private

  def demographics
    StudentSurvey.demographics_filterable
  end
end
