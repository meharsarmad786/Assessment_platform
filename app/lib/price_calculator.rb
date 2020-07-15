# Handles price calculations
module PriceCalculator
  # All constants are in pence
  MIN_COST = 300 * 100
  MAX_COST = 45_000 * 100
  COST_PER_EMPLOYEE = (4_470.0 / 1_499) * 100
  CONSTANT = (300 - 44_700.0 / 1_499) * 100
  
  # This method returns the cost for a GEC membership.
  # Takes an integer for the number_of_employees at the organisation.
  def self.cost(number_of_employees)
    if number_of_employees > 15_000
      return MAX_COST
    elsif number_of_employees < 11
      return MIN_COST
    else
      calculated_cost = COST_PER_EMPLOYEE * number_of_employees + CONSTANT
      # We round(-2) here to return a integer number of pounds in pence
      return calculated_cost.round(-2)
    end
  end
end