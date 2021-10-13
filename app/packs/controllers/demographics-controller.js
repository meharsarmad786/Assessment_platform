import { Controller } from 'stimulus';

// Controls behaviour for demographics filters when viewing results.
export default class extends Controller {
  static targets = ['filter', 'dataContainer', 'mobileDataContainer', 'all'];
  static values = { url: String, comparison: String, assessment: String };

  async applyFilter(e) {
    this.handleAllOption();
    // TODO:
    // Need to sort out the groupings and labels for multiple filters.
    // before this can work with multiple.
    // For now restrict the filters to just one at a time.
    this.handleFilters(e);
    const selectedFilters = this.selectedFilters();
    const response = await fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: JSON.stringify({
        filters: selectedFilters,
        comparison_type: this.comparisonValue,
        anchor_assessment: this.assessmentValue
      })
    });
    // There are multiple containers due to different screen width styling.
    const containers = this.dataContainerTargets;

    if (response.ok) {
      const html = await response.text();

      containers && containers.forEach(container => {
        container.innerHTML = html;
      });
    } else {
      containers && containers.forEach(container => {
        container.innerHTML = 'Something went wrong';
      });
    }
  }

  async resetFilters() {
    this.unCheckFilters();

    const response = await fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: JSON.stringify({
        filters: [],
        comparison_type: this.comparisonValue,
        anchor_assessment: this.assessmentValue
      })
    });
    // There are multiple containers due to different screen width styling.
    const containers = this.dataContainerTargets;

    if (response.ok) {
      const html = await response.text();

      containers && containers.forEach(container => {
        container.innerHTML = html;
      });
    } else {
      containers && containers.forEach(container => {
        container.innerHTML = 'Something went wrong';
      });
    }
  }

  selectedFilters() {
    const selected = [];
    this.filterTargets.forEach((filter) => {
      if (filter.checked) {
        selected.push(filter.value);
      }
    });
    return selected;
  }

  // Until multiple filters are working, uncheck all others
  handleFilters(e) {
    if (this.filterTargets.length > 0) {
      this.filterTargets.forEach((filter) => {
        if (e.target !== filter) {
          filter.checked = false;
        }
      });
    }
  }

  // Keep the all option selected if there are no filters applied.
  handleAllOption() {
    if (this.selectedFilters().length > 0) {
      this.allTargets.forEach(allFilter => {
        allFilter.checked = false;
      })
    } else {
      this.allTargets.forEach(allFilter => {
        allFilter.checked = true;
      })
    }
  }

  unCheckFilters() {
    this.filterTargets.forEach((filter) => filter.checked = false);
  }
}
