# Handles price calculations
module PriceCalculator
  # All constants are in pence
  SCHOOL_COST = 450 * 100 # Default school cost
  NON_MAINTAINED_SCHOOL_COST = 900 * 100 # Default school cost

  # This method returns the cost for a GEC membership.
  # Takes a string for the school typoe
  # Takes an integer for the number_of_trusts, which will be used to calulate an MAT school cost.
  def self.cost(number_of_trusts, school_type)
    if school_type == 'multi_academy_trust'
      SCHOOL_COST * number_of_trusts
    elsif school_type == 'non_maintained_school'
      NON_MAINTAINED_SCHOOL_COST
    else
      SCHOOL_COST
    end
  end
end
