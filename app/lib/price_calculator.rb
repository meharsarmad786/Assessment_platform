# Handles price calculations
module PriceCalculator
  # All constants are in pence

  # Default school cost for A State/ Maintained School OR for each trust of Multi-academy trust (MAT)/ LAs
  SCHOOL_COST = 1000 * 100
  # Default school cost for Non-Maintained/ International School
  NON_MAINTAINED_SCHOOL_COST = 2000 * 100

  # Default cost per student for A State/Maintained school, OR for students in an MAT/LA
  PER_STUDENT_COST = 1 * 100
  # Default cost per student for Non-Maintained/International School
  NON_MAINTAINED_PER_STUDENT_COST = 2 * 100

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

  def self.student_survey_cost(school_type, number_of_students)
    if school_type == 'non_maintained_school'
      number_of_students * NON_MAINTAINED_PER_STUDENT_COST
    else
      number_of_students * PER_STUDENT_COST
    end
  end

  # This is a total price calculation for an assessment that has just been set up
  # and customer reaches the Stripe checkout page
  def self.total_cost(number_of_trusts, school_type, student_surveys_enabled_at, number_of_students)
    if student_surveys_enabled_at
      staff_survey_cost(number_of_trusts, school_type) + student_survey_cost(school_type, number_of_students)
    else
      staff_survey_cost(number_of_trusts, school_type)
    end
  end
end
