import { Controller } from "stimulus"

export default class extends Controller {
  static targets = ["totalCost", "numberOfEmployees", "costPerEmployee",
    'minNumOfEmployeesDesktop', 'minNumOfEmployeesMobile', 'minNumOfTrustsMobile',
    'submitButton', 'multiAcademyTrust', 'numberOfTrusts', 'nonMaintainedSchool']

  // When a user clicks the calculate cost button, a request is made to
  // the server for the price and then the page is updated with the response.
  async calculateCost(event) {
    event.preventDefault();

    const numberOfEmployees = this.numberOfEmployeesTarget.value;
    const numberOfTrusts = this.numberOfTrustsTarget.value;
    const multiAcademyTrust = this.multiAcademyTrustTarget;
    const nonMaintainedSchool = this.nonMaintainedSchoolTarget;

    // If the user inputs a number less than 1
    if (multiAcademyTrust.checked == 1) {
      if (numberOfTrusts < 1 || numberOfEmployees < 1) {
        this._revealMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust)
        this._hideMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust)
        this._resetStylesForTotalCost()
        this._disableSubmitButton();
        return
      }
    } else if (numberOfEmployees < 1) {
      this._revealMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust)
      this._hideMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust)
      this._resetStylesForTotalCost()
      this._disableSubmitButton();
      return
    }

    this._hideMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust)
    console.log("mat", multiAcademyTrust)
    console.log("nms", nonMaintainedSchool)
    console.log("schooltype", this._schoolType(multiAcademyTrust, nonMaintainedSchool))
    // Fetch the cost of the membership
    const params = { school_type: this._schoolType(multiAcademyTrust, nonMaintainedSchool), num_of_trusts: numberOfTrusts };
    const response = await fetch("/memberships/calculate_school_cost.json", {
      method: "POST",
      headers: {
        "X-CSRF-Token": Rails.csrfToken(),
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(params)
    });
    const parsedReponse = await response.json();

    // Update the total cost
    this.totalCostTarget.classList.remove('text-gray-500');
    this.totalCostTarget.innerHTML = `£${this._convertPenceToPounds(parsedReponse.cost)}`;
    // Enable the submit button
    this._enableSubmitButton();
  }

  // Takes pence and converts it to pounds.
  // If the pounds value is a integer, then it returns the value as an integer.
  _convertPenceToPounds(costInPence) {
    if (costInPence % 100 == 0) {
      return costInPence / 100;
    } else {
      return Number.parseFloat(costInPence / 100).toFixed(2);
    }
  }

  _revealMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust) {
    if (numberOfEmployees < 1) {
      // There are two html targets, one for desktop...
      this.minNumOfEmployeesDesktopTarget.classList.remove('hidden');
      // and one for mobile
      this.minNumOfEmployeesMobileTarget.classList.remove('hidden');
    }
    if (multiAcademyTrust.checked == 1 && numberOfTrusts < 1 ) {
      console.log("hello")
      this.minNumOfTrustsMobileTarget.classList.remove('hidden');
    }
  }

  _hideMinNumOfEmployeesMessage(numberOfEmployees, numberOfTrusts, multiAcademyTrust) {
    if (numberOfEmployees > 1) {
      // Number of employees
      // There are two html targets, one for desktop...
      let classList = this.minNumOfEmployeesDesktopTarget.classList;
      if (!classList.contains('hidden')) { classList.add('hidden'); }
      // and one for mobile
      classList = this.minNumOfEmployeesMobileTarget.classList;
      if (!classList.contains('hidden')) { classList.add('hidden'); }
    }

    if (multiAcademyTrust.checked != 1 || (multiAcademyTrust.checked == 1 && numberOfTrusts > 1)) {
      // Number of trusts
      let trustclassList = this.minNumOfTrustsMobileTarget.classList;
      if (!trustclassList.contains('hidden')) { trustclassList.add('hidden'); }
    }
  }

  _enableSubmitButton() {
    const button = this.submitButtonTarget;
    // Enable the button
    button.disabled = false;
    // Change the styling
    const classList = button.classList;
    if (classList.contains('bg-grey-medium-bg')) { classList.remove('bg-grey-medium-bg'); }
    if (!classList.contains('green')) { classList.add('green'); }
  }

  _disableSubmitButton() {
    const button = this.submitButtonTarget;
    // Disabled the button
    button.disabled = true;
    // Change the styling
    const classList = button.classList;
    if (!classList.contains('bg-grey-medium-bg')) { classList.add('bg-grey-medium-bg'); }
    if (classList.contains('green')) { classList.remove('green'); }
  }

  // Reverts the HTML and CSS to the orginal content and styles
  // for the Cost section.
  _resetStylesForTotalCost() {
    const costClassList = this.totalCostTarget.classList;
    if (!costClassList.contains('text-gray-500')) {
      costClassList.add('text-gray-500');
    }
    this.totalCostTarget.innerHTML = "£";
  }

  _schoolType(multiAcademyTrust, nonMaintainedSchool) {
    if (multiAcademyTrust.checked == 1) {
      return "multi_academy_trust"
    }
    else if (nonMaintainedSchool.checked == 1) {
      return "non_maintained_school"
    }
    else {
      return "state_school"
    }
  }

  _number_of_trusts(multiAcademyTrust, numberOfTrusts) {
    if (multiAcademyTrust.checked == 1) {
      return numberOfTrusts
    }
    else {
      return "0"
    }
  }
}
