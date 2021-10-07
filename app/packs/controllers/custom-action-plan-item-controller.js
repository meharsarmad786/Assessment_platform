import  APModalController from "./action-plan-modal-controller"

// This class is used to create custom action plan items.
// NOTE: If you are looking for the stimulus controller that expands action plan
//       items on the action plan page, it's the action-plan-controller.js
export default class extends APModalController {
  static targets = [
    'openModal', 'title', 'notes', 'severity', 'dueDate', 'submit', 'category',
  ];
  static values = { createPath: String };

  async create(event) {
    event.preventDefault();
    const originalButtonCopy = this.submitTarget.innerHTML;

    // Custom Action Plan Items must have title.
    if (!this.titleTarget.value) {
      alert("Your Action plan item must have a title.");
      return;
    }

    const params = {
      title: this.titleTarget.value,
      notes: this.notesTarget.value,
      severity: this.severityTarget.value,
      due_date: this.dueDateTarget.value,
      category: this.categoryTarget.value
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

          // Relaod the page.
          location.reload();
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
