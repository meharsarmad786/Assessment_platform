import { Controller } from "stimulus";

export default class extends Controller {
  static targets = [
    "wondeFields",
    "syncButton",
    "wondeId"
  ];

  toggle(event) {
    const isWondeEnabled = event.target.checked;

    // this.wondeIdTarget.readonly = isWondeEnabled; TODO: discuss this
    this.wondeFieldsTarget.classList.toggle("hidden");
    this.syncButtonTarget.classList.toggle("hidden");
  }
}
