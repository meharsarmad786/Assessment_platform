import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["details", "section", "filterModal", "filterSection", "filter", "submit"];

  expandDetails() {
    this.detailsTarget.classList.toggle("hidden");
    this.sectionTarget.classList.toggle("expanded");
  }

  toggleFilterModal() {
    this.filterModalTarget.classList.toggle("hidden");
  }

  showFilters(e) {
    e.preventDefault();
    this.filterSectionTarget.classList.toggle("hidden");
  }

  toggleSubmit() {
    if (this.filterTargets.filter(filter => filter.checked).length > 0) {
      this.submitTarget.disabled = false;
    } else {
      this.submitTarget.disabled = true;
    };
  }
}
