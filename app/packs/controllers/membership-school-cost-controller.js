import { Controller } from "stimulus"

export default class extends Controller {
  static targets = ['form', 'totalCost', 'numberOfEmployees', 'staffAndStudents',
    'staffOnly', 'costPerEmployee', 'minNumOfEmployees', 'minNumOfTrusts', 'minNumOfStudents',
    'submitButton', 'multiAcademyTrust', 'numberOfTrusts', 'nonMaintainedSchool',
    'numberOfStudentsInput', 'numberOfStudentsButton', 'numberOfStudentsCost',
    'numberOfStudentsRow', 'whatsIncludedStaffAndStudents', 'whatsIncludedStaffOnly',
    'mobileStaffOnlyCalculateButton', 'mobileStaffAndStudentsCalculateButton', 'numberOfStudentsMobileInput', 'totalStudentCostMobile']

  // When a user clicks the calculate cost button, a request is made to
  // the server for the price and then the page is updated with the response.
  async calculateCost(event) {
    event.preventDefault();

    const numberOfEmployees = this.numberOfEmployeesTarget.value;

    // If the user inputs a number less than 1
    if (this.multiAcademyTrustTarget.checked == 1) {
      if (this.numberOfTrustsTarget.value < 1 || numberOfEmployees < 1) {
        this._revealMinNumOfEmployeesMessage();
        this._hideMinNumOfEmployeesMessage();
        this._resetStylesForTotalCost();
        this._disableSubmitButton();
        return;
      }
    } else if (numberOfEmployees < 1) {
      this._revealMinNumOfEmployeesMessage();
      this._hideMinNumOfEmployeesMessage();
      this._resetStylesForTotalCost();
      this._disableSubmitButton();
      return;
    }

    this._hideMinNumOfEmployeesMessage();

    // Fetch the cost of the membership
    const response = await fetch('/memberships/calculate_cost.json', {
      method: 'POST',
      headers: {
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: new FormData(this.formTarget)
    });
    const parsedReponse = await response.json();

    // Update the total cost
    this.totalCostTarget.classList.remove('text-gray-400');
    this.totalCostTarget.innerHTML = `£${this._convertPenceToPounds(parsedReponse.cost)}`;
    // Enable the submit button
    this._enableSubmitButton();
  }

  async calculateStudentAndStaffCost(event) {
    event.preventDefault();

    const numberOfEmployees = this.numberOfEmployeesTarget.value;
    const numberOfStudentsValue = this.numberOfStudentsInputTarget.value;

    if (this.multiAcademyTrustTarget.checked == 1) {
      if (this.numberOfTrustsTarget.value < 1 || this.numberOfStudentsInputTarget.value < 1 || this.numberOfTrustsTarget.value == null || this.numberOfStudentsInputTarget.value == null) {
        this._revealMinNumOfEmployeesMessage();
        this._hideMinNumOfEmployeesMessage();
        this._resetStylesForTotalCost();
        this._disableSubmitButton();
        return;
      }

    } else if (numberOfEmployees < 1) {
      this._revealMinNumOfEmployeesMessage();
      this._hideMinNumOfEmployeesMessage();
      this._resetStylesForTotalCost();
      this._disableSubmitButton();
      return;

    } else if (numberOfStudentsValue < 1) {
      this._revealMinNumOfEmployeesMessage();
      this._hideMinNumOfEmployeesMessage();
      this._resetStylesForTotalCost();
      this._disableSubmitButton();
      return;
    }

    // Fetch the cost of the student surveys
    const response = await fetch('/memberships/calculate_student_survey_cost.json', {
      method: 'POST',
      headers: {
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: new FormData(this.formTarget)
    });
    const parsedResponse = await response.json();

    // Update Staff Surveys cost
    this.totalCostTarget.classList.remove('text-gray-400');
    this.totalCostTarget.innerHTML = `£${this._convertPenceToPounds(parsedResponse.staffCost)}`;

    // Update Student Surveys cost for mobile
    this.totalStudentCostMobileTarget.classList.remove('text-gray-400');
    this.totalStudentCostMobileTarget.innerHTML = `£${this._convertPenceToPounds(parsedResponse.studentCost)}`;

    // Update Student Surveys cost for desktop
    this.numberOfStudentsCostTarget.classList.remove('text-gray-400');
    this.numberOfStudentsCostTarget.innerHTML = `£${this._convertPenceToPounds(parsedResponse.studentCost)}`;

    // Enable the submit button
    this._enableSubmitButton();
  }

  async hideStudentRow(event) {
    event.preventDefault();

    if (this.staffOnlyTarget.checked == 1) {
      this.whatsIncludedStaffAndStudentsTargets.forEach((el) => el.classList.add('hidden'));
      this.whatsIncludedStaffOnlyTargets.forEach((el) => el.classList.remove('hidden'));
      this.numberOfStudentsRowTargets.forEach((el) => el.classList.add('hidden'));
      // mobile
      this.mobileStaffAndStudentsCalculateButtonTargets.forEach((el) => el.classList.add('hidden'));
      this.mobileStaffOnlyCalculateButtonTargets.forEach((el) => el.classList.remove('hidden'));
      this.numberOfStudentsMobileInputTargets.forEach((el) => el.classList.add('hidden'));
    }
    this.whatsIncludedStaffAndStudentsTarget.classList.add('hidden');
    this.whatsIncludedStaffOnlyTarget.classList.remove('hidden');
    this.totalStudentCostMobileTarget.classList.add('hidden');
  }

  async showStudentRow(event) {
    event.preventDefault();

    if (this.staffAndStudentsTarget.checked == 1) {
      this.whatsIncludedStaffAndStudentsTargets.forEach((el) => el.classList.remove('hidden'));
      this.whatsIncludedStaffOnlyTargets.forEach((el) => el.classList.add('hidden'));
      this.numberOfStudentsRowTargets.forEach((el) => el.classList.remove('hidden'));
      // mobile
      this.mobileStaffAndStudentsCalculateButtonTargets.forEach((el) => el.classList.remove('hidden'));
      this.mobileStaffOnlyCalculateButtonTargets.forEach((el) => el.classList.add('hidden'));
      this.numberOfStudentsMobileInputTargets.forEach((el) => el.classList.remove('hidden'));
      this.totalStudentCostMobileTargets.forEach((el) => el.classList.remove('hidden'));
    }
    this.whatsIncludedStaffAndStudentsTarget.classList.remove('hidden');
    this.whatsIncludedStaffOnlyTarget.classList.add('hidden');
    this.calculateCostMobileTarget.classList.add('mx-auto');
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

  _revealMinNumOfEmployeesMessage() {
    if (this.numberOfEmployeesTarget.value < 1) {
      this.minNumOfEmployeesTargets.forEach((el) => el.classList.remove('hidden'));
    }
    if (this.multiAcademyTrustTarget.checked == 1 && this.numberOfTrustsTarget.value < 1 ) {
      this.minNumOfTrustsTarget.classList.remove('hidden');
    }
    if (this.staffAndStudentsTarget.checked == 1 && this.numberOfStudentsInputTarget.value < 1) {
      console.log(this.numberOfStudentsInputTarget.value);
      this.minNumOfStudentsTargets.forEach((el) => el.classList.remove('hidden'));
    }
  }

  _hideMinNumOfEmployeesMessage() {
    if (this.numberOfEmployeesTarget.value > 1) {
      // Number of employees
      this.minNumOfEmployeesTargets.forEach((el) => el.classList.add('hidden'));
    }

    if (this.multiAcademyTrustTarget.checked != 1 || (this.multiAcademyTrustTarget.checked == 1 && this.numberOfTrustsTarget.value >= 1)) {
      // Number of trusts
      this.minNumOfTrustsTarget.classList.add('hidden');
    }

    if (this.staffOnlyTarget.checked != 1 && this.numberOfStudentsInputTarget.value >= 1) {
      // Number of students
      this.minNumOfStudentsTarget.classList.add('hidden');
    }
  }

  _enableSubmitButton() {
    const button = this.submitButtonTarget;
    // Enable the button
    button.disabled = false;
    // Change the styling
    const classList = button.classList;
    classList.remove('bg-grey-medium-bg');
    classList.add('green');
  }

  _disableSubmitButton() {
    const button = this.submitButtonTarget;
    // Disabled the button
    button.disabled = true;
    // Change the styling
    const classList = button.classList;
    classList.add('bg-grey-medium-bg');
    classList.remove('green');
  }

  // Reverts the HTML and CSS to the orginal content and styles
  // for the Cost section.
  _resetStylesForTotalCost() {
    this.totalCostTarget.classList.add('text-gray-400');
    this.totalCostTarget.innerHTML = '£';
  }
}
