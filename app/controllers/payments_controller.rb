# Responsible for directing owners to and receiving them from Stripe Checkout.
class PaymentsController < ApplicationController
  before_action :find_assessment

  # Creates a Checkout session in Stripe and renders the `new` page which
  # immediately redirects users to a Stripe checkout page.
  def new
    Stripe.api_key = Rails.application.credentials.stripe[:secret_key]

    @session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items: [{
        price_data: {
          currency: 'gbp',
          product_data: {
            name: 'Membership',
          },
          unit_amount: PriceCalculator.cost(@assessment.num_of_respondents),
        },
        quantity: 1,
      }],
      mode: 'payment',
      customer_email: current_user.email,
      success_url: success_payments_url,
      cancel_url: root_url,
    )
  end

  # After sucessful payment, the assessment's paid attribute is updated and
  # the user is redirected to the dashboard.
  def success
    @assessment.update(paid: true)
    flash[:notice] = 'Thank you for your payment'
    redirect_to root_path
  end

  private
  def find_assessment
    @assessment = current_user.owner_of.current_assessment
  end
end
