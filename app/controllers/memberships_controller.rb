# Responsible for capturing the number of new respondents and presenting the
# cost to the user.
class MembershipsController < ApplicationController
  def new; end

  def renew
    @organisation = Organisation.find_by(id: params[:organisation_id])

    render 'renew'
  end

  def create
    respondents_string = params[:num_of_respondents]
    school_type = params[:school_type]
    wants_student_surveys = params[:wants_student_surveys]
    num_of_schools = params[:num_of_schools]

    if not_integer?(respondents_string)
      flash[:alert] = 'The number of staff must be a whole number.'
      redirect_to new_membership_path
      return
    end

    respondents = respondents_string.to_i
    if respondents < 1
      flash[:alert] = 'The number of staff must be 1 or greater.'
      redirect_to new_membership_path
      return
    end
    redirect_to new_user_registration_path(num_of_respondents: respondents, school_type: school_type, wants_student_surveys: wants_student_surveys, num_of_schools: num_of_schools)
  end

  def renew_create
    @organisation = Organisation.find_by(id: params[:organisation_id])

    respondents_string = params[:num_of_respondents]

    if not_integer?(respondents_string)
      flash[:alert] = 'The number of staff must be a whole number.'
      redirect_to renew_membership_path
      return
    end

    respondents = respondents_string.to_i
    if respondents < 1
      flash[:alert] = 'The number of staff must be a whole number.'
      redirect_to renew_membership_path
      return
    end

    # Get the current active surveys for Staff and Reps.
    active_employee_survey = ActiveSurvey.find_by(respondent_type: :employee)
    active_representative_survey = ActiveSurvey.find_by(respondent_type: :representative)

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
  def calculate_cost
    number_of_trusts = params[:num_of_schools].to_i
    school_type = params[:school_type]
    cost = PriceCalculator.cost(number_of_trusts, school_type)
    render json: { cost: cost }
  end

  def calculate_student_survey_cost
    number_of_trusts = params[:num_of_schools].to_i
    school_type = params[:school_type]
    staff_cost = PriceCalculator.cost(number_of_trusts, school_type)
    student_cost = PriceCalculator.student_survey_cost(number_of_trusts, school_type)
    render json: {
      staffCost: staff_cost,
      studentCost: student_cost
    }
  end

  private

  # Checks to see if the String argument is not an integer
  def not_integer?(str)
    str.to_i.to_s != str
  end
end
