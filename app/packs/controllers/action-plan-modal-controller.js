import { Controller } from "stimulus"

// This class is used to open the action plan item modal.
// NOTE: If you are looking for the stimulus controller that expands action plan
//       items on the action plan page, it's the action-plan-controller.js
export default class extends Controller {
  static targets = [ 'modal' ];

  toggleModal() {
    this.modalTarget.classList.toggle("hidden");
  }
}
