module PriceCalculator
  # All numbers are in pence
  MIN_COST = 30_000
  MAX_COST = 4_500_000
  # y = mx + c
  # M is the lines gradient
  M = 300
  # C is the y-intercept
  C = 27_000
  
  def self.cost(number_of_employees)
    p number_of_employees
    if number_of_employees < 10
      return MIN_COST
    elsif number_of_employees > 15_000
      return MAX_COST
    else
      return M * number_of_employees + C
    end
  end
end