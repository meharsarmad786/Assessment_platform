class SelfAssessmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_assessment_and_organisation

  # Kick-off a self-assessment. If the organisation 'about' information hasn't
  # yet been provided, the organisation owner will be asked to complete it before
  # they can go to fill out the self-assessment.
  def create
    location = @assessment.organisation.locations.find_by(id: params[:location_id])

    ActiveRecord::Base.transaction do
      @self_assessment = current_user.self_assessments.create
      Submission.create!(result: @self_assessment, assessment: @assessment, location: location)

      unless @self_assessment.persisted?
        raise ActiveRecord::Rollback
        redirect_to root_path, alert: 'Oops, something went wrong! Please try again' and return
      end
    end

    # If this is the organisation owner, they must complete a form to tell us
    # about their organisation before they can proceed with the self-assessment.
    if current_user == @organisation.owner && !@organisation.about_information_complete?
      redirect_to edit_organisation_path(@organisation, self_assessment_id: @self_assessment.id)
    else
      redirect_to self_assessment_section_path(@self_assessment, 1)
    end
  end

  private

  def find_assessment_and_organisation
    @assessment = Assessment.find params[:assessment_id]
    @organisation = @assessment.organisation
  end
end
