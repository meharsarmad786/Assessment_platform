import { Controller } from 'stimulus';

// Controls behaviour for demographics filters when viewing results.
export default class extends Controller {
  static targets = ['filter', 'dataContainer', 'allTabContainer', 'all', 'dataTab', 'allTab', 'dataPanel', 'allPanel'];
  static values = { url: String, comparison: String, activeAssessmentYear: String };

  initialize() {
    this.activeAssessmentYear = this.activeAssessmentYearValue;
    this.activeFilters = [];
  }

  filterDemographics(filters, screenType) {
    fetch(`${this.urlValue}?filters=${filters}&assessment_year=${this.activeAssessmentYear}&screen_type=${screenType}`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      }
    }).then(response => response.json())
      .then(data => {
        this.dataContainerTargets.forEach((container) => {
          container.innerHTML = data.html;
        })
      })
      .catch(console.error);
  }

  handleTabChange(event) {
    this.setYear(event);
    // get filters from state, they don't change between tab switches.
    this.filterDemographics(this.activeFilters);
  }

  applyFilter(e) {
    console.log(e.target.dataset.screenType)
    this.handleAllOption();
    // TODO: multiple filters
    // Need to sort out the groupings and labels for multiple filters.
    // For now restrict the filters to just one at a time.
    this.handleFilters(e);

    // find the currently selected filters.
    this.filterDemographics(this.selectedFilters())
  }

  resetFilters() {
    this.allTargets.forEach(allFilter => { allFilter.checked = true });
    this.unCheckFilters();
    // no filters, return all demographics.
    this.filterDemographics([]);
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

  handleTabs(data) {
    if (!data.top_3_bottom_3_enabled) {
      const activeYearAllPanels = this.allPanelTargets.filter((panel) => panel.dataset.demographicsId === this.activeAssessmentYear);
      const activeYearAllTabs = this.allTabTargets.filter((panel) => panel.dataset.demographicsId === this.activeAssessmentYear);

      // show the all tab for the correct year
      this.allPanelTargets.forEach((panel) => {
        if (activeYearAllPanels.includes(panel)) {
          panel.classList.remove('hidden');
        } else {
          panel.classList.add('hidden');
        }
      })
      // hide all top 3 / bottom 3 panels
      this.dataPanelTargets.forEach((panel) => {
        panel.classList.add('hidden');
      })
      // de-activate any top 3 / bottom 3 tabs
      this.dataTabTargets.forEach((tab) => {
        tab.classList.remove(...this.activeTabClasses());
      })
      // activate the all tab for the correct year
      this.allTabTargets.forEach((tab) => {
        if (activeYearAllTabs.includes(tab)) {
          tab.classList.add(...this.activeTabClasses());
        } else {
          tab.classList.remove(...this.activeTabClasses());
        }
      })
    }
  }

  activeTabClasses() {
    return ['border-b-2', 'border-grey-cta', 'text-grey-cta', 'font-semibold', 'pb-3'];
  }
}
