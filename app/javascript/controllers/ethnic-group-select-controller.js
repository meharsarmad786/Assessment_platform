import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ["group", "selection"];

  highlightGroup() {
    // If any of the other groups are currently highlighted, un-highlight them.
    this.groupTargets.forEach(el => {
      if (el.classList.contains('active')) {
        el.classList.remove('active');
      }
    });

    // Highlight the correct group
    let group = event.target.closest('.group');
    group.classList.toggle('active');
  }
}
