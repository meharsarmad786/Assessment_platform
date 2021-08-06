# Responsible for capturing the number of new respondents and presenting the
# cost to the user.
class MembershipsController < ApplicationController
  def new
    @organisation_type = params[:organisation_type]

    # In case someone tries to sign up by visiting 'memberships/new', take them
    # back to the start. They have to choose what type of organisation they want
    # to sign up for!
    redirect_to root_path and return unless @organisation_type.present?

    unless ['school', 'business'].include?(@organisation_type)
      flash[:alert] = 'Invalid organisation type'
      redirect_back fallback_location: root_url
      return
    end

    if @organisation_type == 'school'
      @price = Rails.configuration.fixed_school_price / 100
      render 'new_school'
      return
    else
      render 'new_business'
      return
    end
  end

  def renew
    @organisation = Organisation.find_by(id: params[:organisation_id])

    # In case someone tries to sign up by visiting 'memberships/new', take them
    # back to the start. They have to choose what type of organisation they want
    # to sign up for!

    if @organisation.organisation_type == 'school'
      @price = Rails.configuration.fixed_school_price / 100
      render 'renew_school'
      return
    else
      render 'renew_business'
      return
    end
  end

  # This create doesn't actually create anything. It takes the
  # num_of_respondents and passes it to sign up view (Registrations#new).
  def create
    respondents_string = params[:num_of_respondents]
    respondent_type = params[:organisation_type] == 'school' ? 'staff' : 'employees' ;

    if is_not_integer?(respondents_string)
      flash[:alert] = "The number of #{respondent_type} must be a whole number."
      redirect_to new_membership_path
      return
    end

    respondents = respondents_string.to_i
    if respondents < 1
      flash[:alert] = "The number of #{respondent_type} must be 1 or greater."
      redirect_to new_membership_path
      return
    end

    redirect_to new_user_registration_path(num_of_respondents: respondents, organisation_type: params[:organisation_type])
  end

  # This create doesn't actually create anything. It takes the
  # num_of_respondents and passes it to sign up view (Registrations#new).
  def renew_create
    @organisation = Organisation.find_by(id: params[:organisation_id])

    respondents_string = params[:num_of_respondents]
    respondent_type = params[:organisation_type] == 'school' ? 'staff' : 'employees' ;

    if is_not_integer?(respondents_string)
      flash[:alert] = "The number of #{respondent_type} must be a whole number."
      redirect_to renew_membership_path
      return
    end

    respondents = respondents_string.to_i
    if respondents < 1
      flash[:alert] = "The number of #{respondent_type} must be 1 or greater."
      redirect_to renew_membership_path
      return
    end

    # Get the current two active surveys.
    active_employee_survey = ActiveSurvey.find_by(respondent_type: :employee, organisation_type: @organisation.organisation_type)
    active_representative_survey = ActiveSurvey.find_by(respondent_type: :representative, organisation_type: @organisation.organisation_type)

    @assessment = @organisation.assessments.create!(
      num_of_respondents: respondents_string.to_i,
      employee_survey: active_employee_survey.survey,
      representative_survey: active_representative_survey.survey
    )

    redirect_to new_payment_path
  end

  # Custom path for estimating the cost of a GEC membership.
  def calculate_cost
    number_of_respondents = params[:num_of_respondents].to_i
    cost = PriceCalculator.cost(number_of_respondents)
    render json: { cost: cost }
  end

  private
  # Checks to see if the String argument is not an integer
  def is_not_integer?(str)
    str.to_i.to_s != str
  end
end
