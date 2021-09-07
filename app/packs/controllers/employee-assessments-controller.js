import { Controller } from "stimulus"

// This changeAssessment event fires when the user changes the assessment on
// the employee results page.
export default class extends Controller {
  changeAssessment() {
    const element = document.getElementById("assessment_id");
    const path = `/assessments/${element.value}/employee_results`;
    location.href = path;
  }
}
