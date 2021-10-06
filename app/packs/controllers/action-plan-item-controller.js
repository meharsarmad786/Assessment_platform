import { Controller } from "stimulus"

// This class is used to create action plan items from recommendations on the
// employee results page.
// NOTE: If you are looking for the stimulus controller that expands action plan
//       items on the action plan page, it's the action-plan-controller.js
export default class extends Controller {
  static targets = [
    'openModal', 'modal', 'notes', 'severity', 'dueDate', 'submit'
  ];
  static values = {
    recommendationId: String,
    createPath: String
  }

  toggleModal() {
    this.modalTarget.classList.toggle("hidden");
  }

  async create(event) {
    event.preventDefault();
    const originalButtonCopy = this.submitTarget.innerHTML;

    const params = {
      recommendation_id: this.recommendationIdValue,
      notes: this.notesTarget.value,
      severity: this.severityTarget.value,
      due_date: this.dueDateTarget.value
    };

    // Modify button so that it is in the "pending" state
    this.submitTarget.disabled = true;
    this.submitTarget.innerHTML = 'Adding to plan ...';
    this.submitTarget.classList.replace('black', 'grey');
    this.submitTarget.classList.add('cursor-default');

    const response = await fetch(this.createPathValue, {
      method: "POST",
      headers: {
        "X-CSRF-Token": Rails.csrfToken(),
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(params)
    });

    // These timeouts are here for aesthetic reasons.
    setTimeout(
      response => {
        if (response.ok) {
          // Modify button so that it is in the "success" state
          this.submitTarget.innerHTML = 'Added to plan';
          this.submitTarget.classList.replace('grey', 'green');
          // Modify the button on the recommendation.
          this.openModalTarget.innerHTML = 'Added to plan';
          this.openModalTarget.classList.replace('black', 'green');
          this.openModalTarget.classList.add('cursor-default');
          this.openModalTarget.disabled = true;
          // Remove the modal from the DOM.
          setTimeout(() => this.modalTarget.remove(), 1000);
        } else {
          // Raise an alert and reset the button
          alert("Something went wrong. Please try adding the recommendation to your action plan again.");
          this.submitTarget.disabled = false;
          this.submitTarget.innerHTML = originalButtonCopy;
          this.submitTarget.classList.replace('grey', 'black');
          this.submitTarget.classList.remove('cursor-default');
        }
      },
      1000,
      response
    );
  }
}
