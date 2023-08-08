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
    students_on_role_string = params[:students_on_role]
    school_type = params[:school_type]
    num_of_schools = params[:num_of_schools]
    wants_student_surveys = ActiveModel::Type::Boolean.new.cast(params[:wants_student_surveys])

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

    registration_params = {
      num_of_respondents: respondents,
      school_type: school_type,
      wants_student_surveys: wants_student_surveys,
      num_of_schools: num_of_schools
    }

    # If owner selected student surveys as an option
    # We do an extra validation of students_on_role
    if wants_student_surveys
      if not_integer?(students_on_role_string)
        flash[:alert] = 'The number of students must be a whole number.'
        redirect_to new_membership_path
        return
      end

      students = students_on_role_string.to_i
      if students < 1
        flash[:alert] = 'The number of students must be 1 or greater.'
        redirect_to new_membership_path
        return
      end

      registration_params.merge!(students_on_role: students)
    end

    redirect_to new_user_registration_path(registration_params)
  end

  def renew_create
    @organisation = Organisation.find_by(id: params[:organisation_id])

    respondents_string = params[:num_of_respondents]
    students_on_role_string = params[:students_on_role]
    wants_student_surveys = ActiveModel::Type::Boolean.new.cast(params[:wants_student_surveys])
    num_of_schools = params[:num_of_schools]

    if not_integer?(respondents_string)
      flash[:alert] = 'The number of staff must be a whole number.'
      redirect_to renew_membership_path
      return
    end

    respondents = respondents_string.to_i
    if respondents < 1
      flash[:alert] = 'The number of staff must be 1 or greater.'
      redirect_to renew_membership_path
      return
    end

    # Get the current active surveys for Staff and Reps.
    active_employee_survey = ActiveSurvey.find_by(respondent_type: :employee)
    active_representative_survey = ActiveSurvey.find_by(respondent_type: :representative)
    active_student_survey = ActiveSurvey.find_by(respondent_type: :student)

    assessment_params = {
      num_of_respondents: respondents,
      employee_survey: active_employee_survey.survey,
      representative_survey: active_representative_survey.survey,
      student_survey: active_student_survey.survey,
      num_of_schools: num_of_schools
    }

    # If owner selected student surveys as an option
    # We do an extra validations for students_on_role
    if wants_student_surveys
      if not_integer?(students_on_role_string)
        flash[:alert] = 'The number of students must be a whole number.'
        return redirect_to renew_membership_path
      end

      students = students_on_role_string.to_i
      if students < 1
        flash[:alert] = 'The number of students must be 1 or greater.'
        return redirect_to renew_membership_path
      end

      # Specify number of students that will take the Student Survey
      assessment_params.merge!(
        students_on_role: students
      )
    end

    @assessment = @organisation.assessments.create!(assessment_params)
    new_membership_date = @organisation.membership_active_until < Date.today ? 1.year.from_now : (@organisation.membership_active_until + 1.year)

    organisation_update_params = { membership_active_until: new_membership_date }

    # Activate new membership and enable student surveys if selected
    organisation_update_params.merge!(student_surveys_enabled_at: Time.now) if wants_student_surveys
    @organisation.update!(organisation_update_params)

    redirect_to new_payment_path
  end

  # Custom path for estimating the cost of a GEC membership.
  def calculate_staff_survey_cost
    number_of_trusts = params[:num_of_schools].to_i
    school_type = params[:school_type]
    cost = PriceCalculator.staff_survey_cost(number_of_trusts, school_type)
    render json: { cost: cost }
  end

  def calculate_staff_and_student_survey_cost
    number_of_trusts = params[:num_of_schools].to_i
    number_of_students = params[:students_on_role].to_i
    school_type = params[:school_type]
    staff_cost = PriceCalculator.staff_survey_cost(number_of_trusts, school_type)
    student_cost = PriceCalculator.student_survey_cost(school_type, number_of_students)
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
