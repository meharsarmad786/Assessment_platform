# Responsible for directing owners to and receiving them from Stripe Checkout.
class PaymentsController < ApplicationController
  before_action :authenticate_user!, except: :success_webhook
  before_action :find_assessment, except: :success_webhook
  skip_before_action :verify_authenticity_token, only: :success_webhook
  skip_before_action :authenticate_with_balrog!, only: :success_webhook if ENV['BALROG']

  def new; end

  # Creates a Checkout session in Stripe and renders the `new` page which
  # immediately redirects users to a Stripe checkout page.
  def create_checkout_session
    organisation_type = current_user.owner_of.organisation_type
    cost = if organisation_type == 'business'
      PriceCalculator.business_cost(@assessment.num_of_respondents)
    else
      PriceCalculator.school_cost(@assessment.num_of_schools, @assessment.organisation.school_type)
    end

    line_item = {
      price_data: {
        currency: 'gbp',
        product_data: {
          name: 'Membership',
        },
        unit_amount: cost,
      },
      quantity: 1,
    }

    # Add tax, if defined.
    if Rails.configuration.stripe_tax_rate_id
      line_item[:dynamic_tax_rates] = [Rails.configuration.stripe_tax_rate_id]
    end

    session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items: [line_item],
      mode: 'payment',
      customer_email: current_user.email,
      allow_promotion_codes: true,
      success_url: success_payments_url,
      cancel_url: root_url,
    )

    render json: {
      session: session,
      public_key: Rails.application.credentials.stripe[:public_key][Rails.application.config.stripe_environment]
    }
  end

  # After sucessful payment, the assessment's paid attribute is updated
  def success_webhook
    endpoint_secret = Rails.application.credentials.stripe[:webhook_key][Rails.application.config.stripe_environment]
    payload = request.body.read
    sig_header = request.headers['Stripe-Signature']
    begin
      event = Stripe::Webhook.construct_event(
        payload, sig_header, endpoint_secret
      )
    rescue JSON::ParserError => e
      Rollbar.error e, 'Stripe::Webhook.construct_event returned JSON::ParserError'
      # Invalid payload
      render json: { error: e, status: 400 }, status: 400
      return
    rescue Stripe::SignatureVerificationError => e
      Rollbar.error e, 'Stripe::Webhook.construct_event returned Stripe::SignatureVerificationError'
      # Invalid signature
      render json: { error: e, status: 400 }, status: 400
      return
    end

    # Handle the checkout.session.completed event
    # Stripe can send a lot of different events but either Stripe handles
    # them for us or we don't care. https://stripe.com/docs/api/events/types
    # Currently, we only do something for 'checkout.session.completed'.
    if event['type'] == 'checkout.session.completed'
      customer_email = event['data']['object']['customer_email']
      assessment = User.find_by!(email: customer_email).owner_of.current_assessment
      assessment.transition_to! :setting_up
    end

    render json: { status: 200 }, status: 200
  end

  # After sucessful payment, the user is redirected to the dashboard.
  def success
    flash[:notice] = 'Thank you for your payment'

    if current_user.viewable_organisation || current_user.non_owner_rep?
      redirect_to root_path and return
    end

    organisation = current_user.owner_of
    assessment = organisation.current_assessment

    if organisation.business?
      redirect_to edit_assessment_path(assessment) and return
    end

    if organisation.school_type == 'multi_academy_trust'
      organisation.update!(has_locations: true, has_departments: false)
      redirect_to new_location_path and return
    end

    redirect_to assessment_path(assessment)
  end

  private

  def find_assessment
    @assessment = current_user.owner_of.current_assessment
  end
end
