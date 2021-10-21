import { Controller } from 'stimulus';

// Controls behaviour for demographics filters when viewing results.
export default class extends Controller {
  static targets = ['filter', 'dataContainer', 'allTabContainer', 'all'];
  static values = { url: String, comparison: String, assessment: String };

  initialize() {
    this.activeAssessmentYear = new Date().getFullYear().toString();
    this.activeFilters = [];
  }

  filterDemographics(filters) {
    fetch(`${this.urlValue}?filters=${filters}&assessment_year=${this.activeAssessmentYear}`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      }
    }).then(response => response.json())
      .then(data => {
        this.updateContainers(data);
      })
      .catch(console.error);
  }

  handleTabChange(event) {
    this.setYear(event);
    // get filters from state, they don't change between tab switches.
    this.filterDemographics(this.activeFilters);
  }

  async applyFilter(e) {
    this.handleAllOption();
    // TODO: multiple filters
    // Need to sort out the groupings and labels for multiple filters.
    // For now restrict the filters to just one at a time.
    this.handleFilters(e);

    // find the currently selected filters.
    this.filterDemographics(this.selectedFilters())
  }

  async resetFilters() {
    this.allTargets.forEach(allFilter => {
      allFilter.checked = true;
    })
    this.unCheckFilters();
    // no filters, return all demographics.
    this.filterDemographics([])
  }

  setYear(event) {
    this.activeAssessmentYear = event.target.attributes.label.value;
  }

  selectedFilters() {
    const selected = [];
    this.filterTargets.forEach((filter) => {
      if (filter.checked) {
        selected.push(filter.value);
      }
    });
    this.activeFilters = selected;
    return selected;
  }

  // Until multiple filters are working, uncheck all others.
  handleFilters(e) {
    if (this.filterTargets.length > 0 && this.selectedFilters().length > 0) {
      this.filterTargets.forEach((filter) => {
        if (e.target.value !== filter.value) {
          filter.checked = false;
        } else {
          // for single assessment there are 2 sets of filters on the page,
          // for mobile/desktop this keeps them in sync.
          filter.checked = true;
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
    this.activeFilters = []; // reset
    this.filterTargets.forEach((filter) => filter.checked = false);
  }

  updateContainers(data) {
    const top3Bottom3containers = this.dataContainerTargets; // consider renaming to top3Bottom3ContainerTarget
    const allDemographicsContainers = this.allTabContainerTargets;
    const top3Bottom3Enabled = data.top_3_bottom_3_enabled;
    const top3Bottom3Html = data.top_3_bottom_3_html;
    const allHtml = data.all_html;

    if (top3Bottom3Enabled) {
      top3Bottom3containers && this.renderContent(top3Bottom3containers, top3Bottom3Html)
    } else {
      top3Bottom3containers && this.renderContent(top3Bottom3containers, allHtml)
    }

    allDemographicsContainers && this.renderContent(allDemographicsContainers, allHtml)
  }

  renderContent(containers, html) {
    containers.forEach(container => {
      container.innerHTML = html;
    });
  }
}
