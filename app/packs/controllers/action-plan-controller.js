import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["details", "summary", "notesSummary"];

  expandDetails() {
    this.detailsTarget.classList.toggle("hidden");
    this.summaryTarget.classList.toggle("summary-expanded");
    this.notesSummaryTarget.classList.toggle("invisible");
  }
}
