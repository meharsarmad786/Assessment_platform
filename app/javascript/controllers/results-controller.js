import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["details", "section"];

  expandDetails() {
    this.detailsTarget.classList.toggle("hidden");
    this.sectionTarget.classList.toggle("expanded");
  }

}
