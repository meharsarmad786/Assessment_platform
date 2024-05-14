import { Controller } from "stimulus";

export default class extends Controller {
  static targets = [
    "wondeFields",
    "wondeId"
  ];

  toggle(event) {
    const isWondeEnabled = event.target.checked;

    this.wondeIdTarget.readonly = isWondeEnabled;
    this.wondeFieldsTarget.classList.toggle("hidden");
  }
}
