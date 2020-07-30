# Responsible for handling updates to the Organisation's 'About' fields, as well
# as adding the current gender distribution information to the Assessment.
class OrganisationsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment, :redirect_unless_owner!

  # For organisation owners this is a chance to tell us a bit about their
  # organisation and some other information (e.g. whether they are female led).
  def edit
    @total_sections = Section.where(survey: :representative).count
    if @organisation.organisation_type == 'business'
      @industries = Industry.names
    else
      @educational_setting_types = EducationalSettingType.names
    end
    render "organisations/#{@organisation.organisation_type.to_s}/edit"
  end

  # Simultaneously updates the organisation with its 'about' information, and
  # the assessment with information about the current organisation gender
  # distribution.
  def update
    if @organisation.update(organisation_params) && @assessment.update(assessment_params) &&
        @organisation.about_information_complete? && @assessment.gender_information_complete?
      redirect_to root_path, notice: 'Profile complete!'
    else
      flash.now[:alert] = 'Please complete all the fields'
      # We need these in order to show the :edit template.
      if @organisation.organisation_type == 'business'
        @industries = Industry.names
      else
        @educational_setting_types = EducationalSettingType.names
      end
      render "organisations/#{@organisation.organisation_type.to_s}/edit"
    end
  end

  private

  def find_organisation_and_assessment
    @organisation = Organisation.find(params[:id])
    @assessment = @organisation.current_assessment
  end

  def redirect_unless_owner!
    if @organisation.owner != current_user
      flash[:alert] = 'You do not have permission to do that'
      redirect_to root_path and return
    end
  end

  def organisation_params
    params.require(:organisation).permit(
      :industry, :reason_for_signup, :urn, :educational_setting_type, :website,
      :cluster_chain_or_mat, :student_body_makeup
    )
  end

  def assessment_params
    params.require(:assessment).permit(
      :gender_pay_gap, :female_led, :equal_leadership, :equal_management
    )
  end
end
