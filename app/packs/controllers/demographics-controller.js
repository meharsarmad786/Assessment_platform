import { Controller } from 'stimulus';

// Controls behaviour for demographics filters when viewing results.
export default class extends Controller {
  static targets = ['filter', 'dataContainer', 'allTabContainer', 'all', 'dataTab', 'allTab', 'dataPanel', 'allPanel'];
  static values = { url: String, comparison: String, activeAssessmentYear: String };

  initialize() {
    this.activeAssessmentYear = this.activeAssessmentYearValue;
    this.isAllTab = false; // initially we want to display the top 3 / bottom 3 tab for comparisons.
  }

  fetchDemographics(filters, screenType) {
    fetch(`${this.urlValue}?filters=${filters}&assessment_year=${this.activeAssessmentYear}&screen_type=${screenType}&all_tab=${this.isAllTab}`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': Rails.csrfToken()
      }
    }).then(response => response.json())
      .then(data => {
        this.dataContainerTargets.forEach((container) => { container.innerHTML = data.html });
      })
      .catch(console.error);
  }

  // Called when switching tabs in the year-on-year view to remember the active tab when reloading the partial.
  setAttributes(event) {
    console.log(event.target.attributes.year.value);
    this.activeAssessmentYear = event.target.attributes.year.value;
    console.log(event.target.attributes.all.value);
    this.isAllTab = event.target.attributes.all.value;
  }

  applyFilter(event) {
    this.handleAllOption();
    this.handleFilters(event); // TODO: multiple filters. For now restrict the filters to just one at a time.

    // find the currently selected filters.
    this.fetchDemographics(this.selectedFilters())
  }

  resetFilters() {
    this.allTargets.forEach(allFilter => { allFilter.checked = true });
    this.unCheckFilters();
    // no filters, return all demographics.
    this.fetchDemographics([]);
  }

  // reset all filters to get fetch demographics.
  resetFilters() {
    this.allTargets.forEach((allFilter) => { allFilter.checked = true });
    this.filterTargets.forEach((filter) => filter.checked = false);
    this.fetchDemographics([]);
  }

  selectedFilters() {
    const selected = [];
    this.filterTargets.forEach((filter) => { filter.checked && selected.push(filter.value) });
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

  // Keep the all option selected if there are no filters active.
  handleAllOption() {
    this.allTargets.forEach(allFilter => { allFilter.checked = this.selectedFilters().length === 0; });
  }

  // updateContainers(data) {
  //   const { top_3_bottom_3_enabled: top3Bottom3Enabled, top_3_bottom_3_html: top3Bottom3Html, all_html: allHtml } = data;
  //   const top3Bottom3containers = this.dataContainerTargets;
  //   const allDemographicsContainers = this.allTabContainerTargets;

  //   if (top3Bottom3Enabled) {
  //     top3Bottom3containers && this.renderContent(top3Bottom3containers, top3Bottom3Html);
  //     allDemographicsContainers && this.renderContent(allDemographicsContainers, allHtml);
  //   } else {
  //     top3Bottom3containers && this.renderContent(top3Bottom3containers, allHtml);
  //     allDemographicsContainers && this.renderContent(allDemographicsContainers, allHtml);
  //   }
  // }

  // renderContent(containers, html) {
  //   containers.forEach((container) => { container.innerHTML = html });
  // }

  // handleTabs(data) {
  //   if (!data.top_3_bottom_3_enabled) {
  //     const activeYearAllPanels = this.allPanelTargets.filter((panel) => panel.dataset.demographicsId === this.activeAssessmentYear);
  //     const activeYearAllTabs = this.allTabTargets.filter((panel) => panel.dataset.demographicsId === this.activeAssessmentYear);

  //     // show the all tab for the correct year
  //     this.allPanelTargets.forEach((panel) => {
  //       if (activeYearAllPanels.includes(panel)) {
  //         panel.classList.remove('hidden');
  //       } else {
  //         panel.classList.add('hidden');
  //       }
  //     })
  //     // hide all top 3 / bottom 3 panels
  //     this.dataPanelTargets.forEach((panel) => {
  //       panel.classList.add('hidden');
  //     })
  //     // de-activate any top 3 / bottom 3 tabs
  //     this.dataTabTargets.forEach((tab) => {
  //       tab.classList.remove(...this.activeTabClasses());
  //     })
  //     // activate the all tab for the correct year
  //     this.allTabTargets.forEach((tab) => {
  //       if (activeYearAllTabs.includes(tab)) {
  //         tab.classList.add(...this.activeTabClasses());
  //       } else {
  //         tab.classList.remove(...this.activeTabClasses());
  //       }
  //     })
  //   }
  // }

  // activeTabClasses() {
  //   return ['border-b-2', 'border-grey-cta', 'text-grey-cta', 'font-semibold', 'pb-3'];
  // }
}
