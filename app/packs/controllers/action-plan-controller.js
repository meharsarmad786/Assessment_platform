import { Controller } from "stimulus"

export default class extends Controller {
  static values = { recommendationId: String }

  async createItem(event) {
    event.preventDefault();

    const params = { recommendation_id: this.recommendationIdValue}

    //TODO: disable the button here and enter submitting state.

    const response = await fetch("/action_plan_item.json", {
      method: "POST",
      headers: {
        "X-CSRF-Token": Rails.csrfToken(),
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(params)
    });

    //TODO: If sucessful change the button to the Submitted state
  }
}
