# Handles price calculations
module PriceCalculator
  # All constants are in pence
  MIN_BUSINESS_COST = 500 * 100
  MAX_BUSINESS_COST = 45_000 * 100
  SCHOOL_COST = 150 * 100 # Default school cost
  NON_MAINTAINED_SCHOOL_COST = 500 * 100 # Default school cost

  # This method returns the cost for a GEC membership.
  # Takes an integer for the number_of_employees at the organisation.
  def self.business_cost(number_of_employees)
    price = case number_of_employees
    when 0..10
      MIN_BUSINESS_COST

    # Constants derived from
    # https://docs.google.com/spreadsheets/d/1rNixXH9OkMHBuZdzKII-RgC73I7g8wEP6t1C41MyDH4/edit#gid=1974435715
    # where I've then pulled them through Wolfram Alpha to reduce them to the
    # simplest possible fraction.
    when 11..99
      (14000 / 9.0) * number_of_employees + (310000 / 9.0)
    when 100..999
      (8600 / 9.0) * number_of_employees + (850000 / 9.0)
    when 1000..15_000
      (1725 / 7.0) * number_of_employees + (5625000 / 7.0)
    else
      MAX_BUSINESS_COST
    end

    # Round to an integer number of whole pounds, in pence
    price.round(-2)
  end

  def self.school_cost(number_of_trusts, school_type)
    if school_type == 'multi_academy_trust'
      SCHOOL_COST * number_of_trusts
    elsif school_type == 'non_maintained_school'
      NON_MAINTAINED_SCHOOL_COST
    else
      SCHOOL_COST
    end
  end
end
