import { Controller } from 'stimulus';

// Controls behaviour for demographics filters when viewing results.
export default class extends Controller {
  static targets = ['filter', 'dataContainer', 'allTabContainer', 'all'];
  static values = { url: String, comparison: String, assessment: String };

  initialize() {
    this.assessmentYear = new Date().getFullYear().toString();
    this.activeFilters = [];
    console.log('initialize year', this.assessmentYear)
    console.log('initialize filters', this.activeFilters)
  }

  setYear(event) {
    this.assessmentYear = event.target.attributes.label.value;
    console.log('setYear', this.assessmentYear)
  }

  handleTabChange(event) {
    this.setYear(event);
    console.log('handleTabChange filters', this.activeFilters)

    fetch(this.urlValue, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      'X-CSRF-Token': Rails.csrfToken()
    },
    body: JSON.stringify({
      filters: this.activeFilters, // get filters from state
      assessment_year: this.assessmentYear,
      anchor_assessment: this.assessmentValue
    })
  }).then(response => response.json())
    .then(data => {
      if (this.comparisonValue === 'comparison') {
        console.log('comparison not handled yet')
        this.updateContainersSingleAssessment(data);
      } else {
        this.updateContainersSingleAssessment(data);
      }
    })
    .catch(console.error);
  }

  async applyFilter(e) {
    console.log('applyFilter', this.assessmentYear)
    this.handleAllOption();
    // TODO:
    // Need to sort out the groupings and labels for multiple filters.
    // before this can work with multiple.
    // For now restrict the filters to just one at a time.
    this.handleFilters(e);

    const selectedFilters = this.selectedFilters();
    fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: JSON.stringify({
        filters: selectedFilters,
        assessment_year: this.assessmentYear,
        anchor_assessment: this.assessmentValue
      })
    }).then(response => response.json())
      .then(data => {
        if (this.comparisonValue === 'comparison') {
          console.log('comparison not handled yet')
          this.updateContainersSingleAssessment(data);
        } else {
          this.updateContainersSingleAssessment(data);
        }
      })
      .catch(console.error);
  }

  async resetFilters() {
    console.log('resetsFilters', this.assessmentYear)
    this.unCheckFilters();

    fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: JSON.stringify({
        filters: [],
        assessment_year: this.assessmentYear,
        anchor_assessment: this.assessmentValue
      })
    }).then(response => response.json())
      .then(data => {
        if (this.comparisonValue === 'comparison') {
          console.log('comparison not handled yet')
          this.updateContainersSingleAssessment(data);
        } else {
          this.updateContainersSingleAssessment(data);
        }
      })
      .catch(console.error);
  }

  selectedFilters() {
    const selected = [];
    this.filterTargets.forEach((filter) => {
      if (filter.checked) {
        selected.push(filter.value);
      }
    });
    console.log(selected)
    this.activeFilters = selected;
    console.log('selectedFilters filters', this.activeFilters)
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
    this.activeFilters = []; // reset
    this.filterTargets.forEach((filter) => filter.checked = false);
  }

  updateContainersSingleAssessment(data) {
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
