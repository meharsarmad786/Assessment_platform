import { Controller } from "stimulus";

// Controls behaviour for toggling filters when viewing self-assessment results.
export default class extends Controller {
  static targets = ["filterModal", "filterSection", "filter", "submit"];

  toggleFilterModal() {
    this.filterModalTarget.classList.toggle("hidden");
  }

  showFilters(e) {
    e.preventDefault();
    const filterType = e.currentTarget.dataset.type;
    const section = this.filterSectionTargets.find(section => section.dataset.type == filterType);
    section.classList.toggle("hidden");
  }

  toggleSubmit() {
    if (this.filterTargets.filter(filter => filter.checked).length > 0) {
      this.submitTarget.disabled = false;
    } else {
      this.submitTarget.disabled = true;
    };
  }
}
