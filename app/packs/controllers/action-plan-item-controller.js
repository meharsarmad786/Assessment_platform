import { Controller } from "stimulus"

export default class extends Controller {
  static targets = ["button"];
  static values = { recommendationId: String }

  async createItem(event) {
    event.preventDefault();
    const originalButtonCopy = this.buttonTarget.innerHTML

    const params = { recommendation_id: this.recommendationIdValue};

    // Modify button so that it is in the "pending" state
    this.buttonTarget.disabled = true;
    this.buttonTarget.innerHTML = 'Adding to plan ...'
    this.buttonTarget.classList.replace('black', 'grey');

    const response = await fetch("/action_plan_item.json", {
      method: "POST",
      headers: {
        "X-CSRF-Token": Rails.csrfToken(),
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(params)
    });

    if (response.ok) {
      // Modify button so that it is in the "success" state
      this.buttonTarget.innerHTML = 'Added to plan';
      this.buttonTarget.classList.replace('grey', 'green');
      this.buttonTarget.classList.add('disabled');
    } else {
      // Raise an alert and reset the button
      alert("Something went wrong. Please try adding the recommendation to your action plan again.");
      this.buttonTarget.disabled = false;
      this.buttonTarget.innerHTML = originalButtonCopy;
      this.buttonTarget.classList.replace('grey', 'black');
    }
  }
}
