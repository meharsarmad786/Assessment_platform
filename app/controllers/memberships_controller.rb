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

    if @organisation.organisation_type == 'school'
      @price = Rails.configuration.fixed_school_price / 100
      render 'renew_school'
      return
    else
      render 'renew_business'
      return
    end
  end


  def create
    respondents_string = params[:num_of_respondents]
    respondent_type = params[:organisation_type] == 'school' ? 'staff' : 'employees' ;
    school_type = new_school_type(params[:multi_academy_trust])
    num_of_schools = params[:num_of_schools]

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
    redirect_to new_user_registration_path(num_of_respondents: respondents, organisation_type: params[:organisation_type], school_type: school_type, num_of_schools: num_of_schools)
  end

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
    new_membership_date = @organisation.membership_active_until < Date.today ? 1.year.from_now : (@organisation.membership_active_until + 1.year)
    @organisation.update!(membership_active_until: new_membership_date)

    redirect_to new_payment_path
  end

  # Custom path for estimating the cost of a GEC membership.
  def calculate_business_cost
    number_of_respondents = params[:num_of_respondents].to_i
    cost = PriceCalculator.business_cost(number_of_respondents)
    render json: { cost: cost }
  end

  # Custom path for estimating the cost of a GEC membership.
  def calculate_school_cost
    number_of_trusts = params[:num_of_trusts].to_i
    school_type = params[:school_type]
    cost = PriceCalculator.school_cost(number_of_trusts, school_type)
    render json: { cost: cost }
  end

  private
  # Checks to see if the String argument is not an integer
  def is_not_integer?(str)
    str.to_i.to_s != str
  end

  def new_school_type(multi_academy_trust)
    if multi_academy_trust == "1"
      return 'multi_academy_trust'
    end
  end
end
