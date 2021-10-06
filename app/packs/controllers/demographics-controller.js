import { Controller } from 'stimulus';

// Controls behaviour for demographics filters when viewing results.
export default class extends Controller {
  static targets = ['filter', 'dataContainer'];
  static values = { url: String };

  async applyFilter() {
    const requestBody = new Blob(
      [JSON.stringify({ filters: this.selected_filters() }, null, 2)],
      { type : 'application/json' }
    );

    const response = await fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        "X-CSRF-Token": Rails.csrfToken()
      },
      body: requestBody
    });

    const html = await response.text();

    const container = this.dataContainerTarget;
    container.innerHTML = html;
  }

  selected_filters() {
    const selected = [];
    this.filterTargets.forEach((filter) => {
      if (filter.checked) {
        selected.push(filter.value);
      }
    });
    return selected;
  }
}
