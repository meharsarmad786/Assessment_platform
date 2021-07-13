class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!, :find_assessment_and_organisation,
    :check_user_authorised!, :ensure_assessment_is_paid!

  # Kick-off a self-assessment.
  def create
    location = @assessment.organisation.locations.find_by(id: params[:location_id])

    # Look for an existing self-assessment submission for this location (or
    # an absent location)
    @submission = Submission.
      joins('INNER JOIN self_assessments ON result_id = self_assessments.id').
      where(self_assessments: {user_id: current_user}).
      where(location: location, assessment: @assessment).
      first

    if @submission
      @self_assessment = @submission.result
    else
      begin
        ActiveRecord::Base.transaction do
          @self_assessment = current_user.self_assessments.create!
          @submission = Submission.create!(result: @self_assessment, assessment: @assessment, location: location)
        end
      rescue ActiveRecord::RecordInvalid => e
        Rollbar.error e, "Error creating self assessment"
        redirect_to root_path, alert: 'Oops, something went wrong! Please try again'
        return
      end
    end

    section = @submission.first_incomplete_section

    # If there isn't an incomplete section, take them to the last one
    section = Section.representative.joins(:survey)
      .where(survey: { id: @assessment.surveys.pluck(:id), organisation_type: @assessment.organisation_type })
      .order(number: :desc)
      .first unless section

    redirect_to self_assessment_section_path(@self_assessment, section.number)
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
