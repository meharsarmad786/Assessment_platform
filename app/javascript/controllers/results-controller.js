import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["details", "section", "filterModal", "filters"];

  expandDetails() {
    this.detailsTarget.classList.toggle("hidden");
    this.sectionTarget.classList.toggle("expanded");
  }

  toggleFilterModal() {
    this.filterModalTarget.classList.toggle("hidden");
  }

  showFilters(e) {
    e.preventDefault();
    this.filtersTarget.classList.toggle("hidden");
  }
}
