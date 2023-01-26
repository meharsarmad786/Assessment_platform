# Responsible for handling updates to the Organisation's 'About' fields, as well
# as adding the current gender distribution information to the Assessment.
class OrganisationsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_organisation_and_assessment, :redirect_unless_owner!
  before_action :ensure_assessment_is_paid!

  # For organisation owners this is a chance to tell us a bit about their
  # organisation and some other information (e.g. whether they are female led).
  def edit
    @countries = Country.all
    @educational_setting_types = EducationalSettingType.names
    render 'organisations/edit'
  end

  # Simultaneously updates the organisation with its 'about' information, and
  # the assessment with information about the current organisation.
  def update
    @organisation.assign_attributes(organisation_params)
    @assessment.assign_attributes(assessment_params)
    if @organisation.save && @organisation.about_information_complete? &&
        @assessment.save && @assessment.additional_information_complete?
      redirect_to root_path, notice: 'Profile complete!'
    else
      flash.now[:alert] = 'Please complete all the fields'
      # We need these in order to show the :edit template.
      @educational_setting_types = EducationalSettingType.names
      render 'organisations/edit'
    end
  end

  def data_request
    unless @assessment.in_state? :employee_assessment_processed
      flash.alert = <<~WARN.squish
        You can only request your demographic data if your assessment
        has been completed.
      WARN
      redirect_to root_path and return
    end

    SupportMailer.request_demographic_data(@organisation.id).deliver_later

    flash.notice = <<~MESSAGE.squish
      Your request for the demographic data has been received. We'll be in
      touch once we've got all your data ready.
    MESSAGE
    redirect_to root_path and return
  end

  def student_survey_request
    return if @organisation.student_surveys_enabled_at

    SupportMailer.request_student_survey(@organisation.id).deliver_later
    flash[:notice] = 'Thanks for registering your interest in student surveys. One of our team will be in touch soon!'
    redirect_to root_path and return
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
      :reason_for_signup, :educational_setting_type, :website,
      :cluster_chain_or_mat, :student_body_makeup, :owner_is_senior,
      :represented_organisation
    )
  end

  def assessment_params
    params.require(:assessment).permit(
      :country_id, :gender_pay_gap, :female_led, :equal_leadership,
      :equal_management, :age_phase, :students_on_role, :full_time_staff,
      :part_time_staff, :focusing_on_whole_setting, :cluster_is_using_gec,
      :existing_equalities_policy
    )
  end
end
