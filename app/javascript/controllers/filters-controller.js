import { Controller } from "stimulus";

// Controls behaviour for toggling filters when viewing self-assessment results.
export default class extends Controller {
  static targets = ["filterModal", "modalBg", "filterSection", "filter", "submit"];

  toggleFilterModal() {
    this.filterModalTarget.classList.toggle("hidden");
  }

  showFilters(e) {
    e.preventDefault();
    const filterType = e.currentTarget.dataset.type;
    const section = this.filterSectionTargets.find(section => section.dataset.type == filterType);
    section.classList.toggle("hidden");
    this.setModalBgHeight();
  }

  toggleSubmit() {
    if (this.filterTargets.filter(filter => filter.checked).length > 0) {
      this.submitTarget.disabled = false;
    } else {
      this.submitTarget.disabled = true;
    };
  }
  
  // Checks which is taller, the modal container (screen height) or the actual
  // modal, and changes the height of the dark background accordingly.
  setModalBgHeight() {
    const modalHeight = this.filterModalTarget.clientHeight;
    const actualModalHeight = document.getElementById('inner-modal-container').clientHeight;
    console.log(modalHeight);
    console.log(actualModalHeight);

    if (modalHeight < actualModalHeight) {
      this.modalBgTarget.classList.remove('lg:h-full');
    } else {
      this.modalBgTarget.classList.add('lg:h-full');
    }
  }
}
