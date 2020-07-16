# Responsible for handling updates to the Organisation's 'About' fields, as well
# as adding the current gender distribution information to the Assessment.
# This happens just before the organisation owner first completes a Self-Assessment.
# Once these fields are complete, the user can proceed with their Self-Assessment.
class OrganisationsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment, :redirect_unless_owner!, :find_self_assessment

  # For organisation owners this is a chance to tell us a bit about their
  # organisation and some other information (e.g. whether they are female led).
  def edit
    @total_sections = Section.where(survey: :representative).count
    @industries = Industry.names
  end

  # Simultaneously updates the organisation with its 'about' information, and
  # the assessment with information about the current organisation gender
  # distribution.
  def update
    @organisation.update organisation_params
    @assessment.update assessment_params

    if @organisation.about_information_complete? && @assessment.gender_information_complete?
      # Now the user can complete the self assessment
      redirect_to self_assessment_section_path(@self_assessment, 1)
    else
      flash.now[:alert] = 'Please complete all the fields'
      render :edit
    end
  end

  private

  def find_organisation_and_assessment
    @organisation = Organisation.find(params[:id])
    @assessment = @organisation.current_assessment
  end

  def find_self_assessment
    @self_assessment = current_user.self_assessments.find params[:self_assessment_id]
  end

  def redirect_unless_owner!
    if @organisation.owner != current_user
      flash[:alert] = 'You do not have permission to do that'
      redirect_to root_path and return
    end
  end

  def organisation_params
    params.require(:organisation).permit(:name, :industry, :reason_for_signup)
  end

  def assessment_params
    params.require(:assessment).permit(
      :gender_pay_gap, :female_led, :equal_leadership, :equal_management
    )
  end
end
