module Assessments
  class MembershipsController < ApplicationController

    def new; end
    
    def create
      no_of_employees_string = params[:no_of_employees]

      if is_integer?(no_of_employees_string)
        flash[:alert] = 'The number of employees must be a whole number.'
        redirect_to new_assessments_membership_path
        return
      end

      no_of_employees = no_of_employees_string.to_i
      if no_of_employees < 1
        flash[:alert] = 'The number of employees must be 1 or greater'
        redirect_to new_assessments_membership_path
        return
      end

      redirect_to new_user_registration_path(no_of_employees: no_of_employees)
    end
    
    def calculate_cost
      number_of_employees = params[:no_of_employees].to_i
      cost = PriceCalculator.cost(number_of_employees)
      render json: { cost: cost }
    end

    private
    # Checks to see if the String argument is an integer
    def is_integer?(str)
      str.to_i.to_s != str
    end
  end
end