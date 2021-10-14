import { Controller } from "stimulus";

// This class is used to expands action plan items on the action plan page.
export default class extends Controller {
  static targets = ["details", "summary", "notesSummary"];

  toggleDetails() {
    this.detailsTarget.classList.toggle("hidden");
    this.summaryTarget.classList.toggle("summary-expanded");
    this.notesSummaryTarget.classList.toggle("invisible");
  }
}
