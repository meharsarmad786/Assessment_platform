import { Controller } from "stimulus";

// This class is used to expands action plan items on the action plan page.
// NOTE: If you are looking for the stimulus controller that creates action plan
//       items from recommendations on the employee results page, it's
//       the action-plan-item-controller.js
export default class extends Controller {
  static targets = ["details", "summary", "notesSummary"];

  toggleDetails() {
    this.detailsTarget.classList.toggle("hidden");
    this.summaryTarget.classList.toggle("summary-expanded");
    this.notesSummaryTarget.classList.toggle("invisible");
  }
}
