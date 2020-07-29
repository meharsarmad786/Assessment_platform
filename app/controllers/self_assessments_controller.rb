class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!, :find_assessment_and_organisation, :check_user_authorised!

  # Kick-off a self-assessment.
  def create
    location = @assessment.organisation.locations.find_by(id: params[:location_id])

    ActiveRecord::Base.transaction do
      # TODO: We should check that the self-assessment hasn't already been
      # started, or completed...
      @self_assessment = current_user.self_assessments.create!
      Submission.create!(result: @self_assessment, assessment: @assessment, location: location)

      redirect_to self_assessment_section_path(@self_assessment, 1)
    end
  rescue ActiveRecord::RecordInvalid => e
    Rollbar.error e, "Error creating self assessment"
    redirect_to root_path, alert: 'Oops, something went wrong! Please try again'
  end

  private

  def find_assessment_and_organisation
    @assessment = Assessment.find params[:assessment_id]
    @organisation = @assessment.organisation
  end

  def check_user_authorised!
    # A user is only authorised to start a self-assessment if no reps are
    # assigned and they are the organisation owner, or if they are one of the
    # assigned reps.
    unless current_user.can_complete_self_assessment_for?(@organisation)
      redirect_to root_path, alert: 'You do not have permission to do that'
    end
  end
end
