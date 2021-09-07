import { Controller } from "stimulus"

// This changeAssessment event fires when the user changes the assessment on
// the employee results page.
export default class extends Controller {
  openDropdown() {
    const menu = document.getElementById("previous_assessements_dropdown");
    const downArrow = document.getElementById("previous_assessements_down_arrow");
    const upArrow = document.getElementById("previous_assessements_up_arrow");

    menu.classList.toggle("hidden");
    downArrow.classList.toggle("hidden");
    upArrow.classList.toggle("hidden");
  }
}
