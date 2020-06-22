import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["details", "section"];

  expandDetails() {
    console.log(this.detailsTarget);
    this.detailsTarget.classList.toggle("hidden");
    this.sectionTarget.classList.toggle("expanded");
  }

}
