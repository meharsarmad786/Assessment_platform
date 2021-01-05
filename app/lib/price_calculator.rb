# Handles price calculations
module PriceCalculator
  # All constants are in pence
  MIN_COST = 300 * 100
  MAX_COST = 45_000 * 100
  
  # This method returns the cost for a GEC membership.
  # Takes an integer for the number_of_employees at the organisation.
  def self.cost(number_of_employees)
    price = case number_of_employees
    when 0..10
      MIN_COST

    # Constants derived from 
    # https://docs.google.com/spreadsheets/d/1rNixXH9OkMHBuZdzKII-RgC73I7g8wEP6t1C41MyDH4/edit#gid=1974435715
    # where I've then pulled them through Wolfram Alpha to reduce them to the
    # simplest possible fraction.
    when 11..99
      (16000/9.0) * number_of_employees + (110000/9.0)
    when 100..999
      (8600/9.0) * number_of_employees + (850000/9.0)
    when 1000..15_000
      (1725/7.0) * number_of_employees + (5625000/7.0)
    else
      MAX_COST
    end

    # Round to an integer number of whole pounds, in pence
    price.round(-2)
  end
end
