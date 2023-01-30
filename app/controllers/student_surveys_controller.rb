# Responsible for handling the Student Surveys.
class StudentSurveysController < ApplicationController
  before_action :find_organisation, :find_assessment, :ensure_student_survey_launched!,
    :find_location, only: [:landing_page]

  # Landing page for students that have just clicked the url shared
  # with them by their teacher - generated on the owner/champion's dashboard
  # when launching the student survey.
  #
  # GET organisation_student_surveys_start_url
  def landing_page
    # TODO: when the student clicks 'Let's go! we need to create the student,
    # student survey & submission (with location if present).
    # See staff_surveys_controller #create for similar logic.
    # (maybe this action should be new instead of landing_page thinking about it..?)
  end

  private

  def find_organisation
    @organisation = Organisation.find params[:organisation_id]
  end

  def find_assessment
    @assessment = @organisation.current_assessment
  end

  def ensure_student_survey_launched!
    unless @assessment.student_surveys_launched?
      redirect_to root_path, alert: 'Sorry, this assessment is currently unavailable.'
    end
  end

  def find_location
    @location = @assessment.locations.find_by(id: params[:location_id])
  end
end
