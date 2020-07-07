import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["submitButton", "option"];

  selectOption() {
    this.submitButtonTarget.disabled = false;
  }
}
