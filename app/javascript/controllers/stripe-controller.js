import { Controller } from "stimulus"
import {loadStripe} from '@stripe/stripe-js';

// Redirects the user to the Stripe checkout page.
export default class extends Controller {
  static targets = ["checkout"]

  connect() {
    this.visitCheckout();
  }

  async visitCheckout() {
    const checkoutSessionId = this.checkoutTarget.dataset.checkoutSession
    const stripePublicKey = this.checkoutTarget.dataset.publicKey
    const stripe = await loadStripe(stripePublicKey);
    stripe.redirectToCheckout({ sessionId: checkoutSessionId })
  }
}
