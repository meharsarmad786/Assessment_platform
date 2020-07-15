# Responsible for capturing the number of new respondents and presenting the
# cost to the user.
class MembershipsController < ApplicationController
  def new; end
  
  # This create doesn't actually create anything. It takes the
  # num_of_respondents and passes it to sign up view (Registrations#new).
  def create
    num_of_respondents_string = params[:num_of_respondents]

    if is_not_integer?(num_of_respondents_string)
      flash[:alert] = 'The number of employees must be a whole number.'
      redirect_to new_membership_path
      return
    end

    num_of_respondents = num_of_respondents_string.to_i
    if num_of_respondents < 1
      flash[:alert] = 'The number of employees must be 1 or greater'
      redirect_to new_membership_path
      return
    end

    redirect_to new_user_registration_path(num_of_respondents: num_of_respondents)
  end
  
  # Custom path for estimating the cost of a GEC membership.
  def calculate_cost
    number_of_respondents = params[:num_of_respondents].to_i
    cost = PriceCalculator.cost(number_of_respondents)
    render json: { cost: cost }
  end

  private
  # Checks to see if the String argument is an integer
  def is_integer?(str)
    str.to_i.to_s != str
  end
end