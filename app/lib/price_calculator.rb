# Handles price calculations
module PriceCalculator
  # All constants are in pence

  # Default school cost for A State/ Maintained School OR for each trust of Multi-academy trust (MAT)/ LAs
  SCHOOL_COST = 450 * 100
  # Default school cost for Non-Maintained/ International School
  NON_MAINTAINED_SCHOOL_COST = 900 * 100

  # Default Student Survey cost for A State/ Maintained School OR for each trust of Multi-academy trust (MAT)/ LAs
  STUDENT_SURVEY_COST = 350 * 100
  # Default Student Survey cost for Non-Maintained/ International School
  NON_MAINTAINED_SCHOOL_STUDENT_SURVEY_COST = 700 * 100

  # This method returns the cost for a GEC membership.
  # Takes an integer for the number_of_trusts at the organisation and string for school_type.
  def self.staff_survey_cost(number_of_trusts, school_type)
    if school_type == 'multi_academy_trust'
      SCHOOL_COST * number_of_trusts
    elsif school_type == 'non_maintained_school'
      NON_MAINTAINED_SCHOOL_COST
    else
      SCHOOL_COST
    end
  end

  def self.student_survey_cost(number_of_trusts, school_type)
    if school_type == 'multi_academy_trust'
      STUDENT_SURVEY_COST * number_of_trusts
    elsif school_type == 'non_maintained_school'
      NON_MAINTAINED_SCHOOL_STUDENT_SURVEY_COST
    else
      STUDENT_SURVEY_COST
    end
  end

  # This is a total price calculation for an assessment that has just been set up
  # and customer reaches the Stripe checkout page
  def self.total_cost(number_of_trusts, school_type, student_surveys_enabled_at)
    if student_surveys_enabled_at
      staff_survey_cost(number_of_trusts, school_type) + student_survey_cost(number_of_trusts, school_type)
    else
      staff_survey_cost(number_of_trusts, school_type)
    end
  end
end
