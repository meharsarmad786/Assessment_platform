import { Controller } from "stimulus"
import {loadStripe} from '@stripe/stripe-js';

// Redirects the user to the Stripe checkout page.
export default class extends Controller {
  static targets = ["autoredirect"]

  connect() {
    // If the autodirect autoredirect target is on the page,
    // automatically redirect.
    if (this.autoredirectTarget) {
      this.visitCheckout();
    }
  }

  async visitCheckout() {
    // Fetch a new Checkout session id
    const response = await fetch("/payments/create_checkout_session.json", {
      method: "POST",
      headers: {
        "X-CSRF-Token": Rails.csrfToken(),
        'Content-Type': 'application/json'
      }
    });
    const parsedReponse = await response.json();

    const stripePublicKey = parsedReponse.public_key
    const stripe = await loadStripe(stripePublicKey);
    const checkoutSessionId = parsedReponse.session.id
    stripe.redirectToCheckout({ sessionId: checkoutSessionId })
  }
}
