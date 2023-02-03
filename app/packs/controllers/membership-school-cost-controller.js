import { Controller } from "stimulus"

export default class extends Controller {
  static targets = [
    'costPerEmployee',
    'form',

    // for MAT error
    'minNumOfTrusts',
    // for MAT radio button
    'multiAcademyTrust',
    // for MAT number input
    'numberOfTrusts',

    'nonMaintainedSchool',
    'numberOfStaffCost',
    'numberOfStudentsCost',

    // Surveying Choice Section
    'surveyingChoiceRadioButtonStaffAndStudents',
    'surveyingChoiceRadioButtonStaffOnly',

    // Errors Section
    'errorsContainerStaff',
    'errorsContainerStudent',

    // Enrolment Number Section - Staff
    'labelContainerStaff',
    'enrolmentNumberContainerStaff',
    'enrolmentNumberInputStaff',
    'enrolmentCostContainerStaff',

    // Calculate
    'calculateCostButton',

    // Enrolment Number Section - Students
    'labelContainerStudents',
    'enrolmentNumberContainerStudents',
    'enrolmentNumberInputStudents',
    'enrolmentCostContainerStudents',

    'submitButton',
    'totalCost',
    'totalStudentCostMobile',
    'whatsIncludedStaffAndStudents',
    'whatsIncludedStaffOnly',

  ]

  onClickSurveyingChoiceRadioButtonStaffAndStudents(event) {
    event.preventDefault();
    this.resetNumberOfStaff();
    this.resetNumberOfStudents();
    this.showStudentSection();
    this.resetStylesForCost();
    this.disableSubmitButton();
  };

  onClickSurveyingChoiceRadioButtonStaffOnly(event) {
    event.preventDefault();
    this.resetNumberOfStaff();
    this.resetNumberOfStudents();
    this.hideStudentSection();
    this.resetStylesForCost();
    this.disableSubmitButton();
  };

  onInputEnrolmentNumberInputStaff() {
    this.hideErrors();
  };

  onInputEnrolmentNumberInputStudents() {
    this.hideErrors();
  };

  // When a user clicks the calculate cost button, a request is made to
  // the server for the price and then the page is updated with the response.
  onClickCalculateCostButton(event) {
    event.preventDefault();

    const numberOfTrusts = this.numberOfTrustsTarget.value;
    const numberOfEmployees = this.enrolmentNumberInputStaffTarget.value;
    const numberOfStudents = this.enrolmentNumberInputStudentsTarget.value;

    // Show errors and return if form is invalid
    if (!this.validateForm(numberOfTrusts, numberOfEmployees, numberOfStudents)) { return; }

    if (this.surveyingChoiceRadioButtonStaffOnlyTarget.checked == 1) {
      this.calculateStaffCost(event);
    }
    if (this.surveyingChoiceRadioButtonStaffAndStudentsTarget.checked == 1) {
      this.calculateStudentAndStaffCost(event);
    }
    return;
  };

  // Form is invalid if we're missing any of the values!
  validateForm(numberOfTrusts, numberOfEmployees, numberOfStudents) {
    let formValid = true;
    if (this.multiAcademyTrustTarget.checked == 1 && numberOfTrusts < 1) {
      this.toggleMatError(true);
      formValid = false;
    } else {
      this.toggleMatError(false);
    }

    if (this.surveyingChoiceRadioButtonStaffAndStudentsTarget.checked == 1 && numberOfStudents < 1) {
      this.toggleStudentError(true);
      formValid = false;
    } else {
      this.toggleStudentError(false);
    }

    if (numberOfEmployees < 1) {
      this.toggleStaffError(true);
      formValid = false;
    } else {
      this.toggleStaffError(false);
    }

    return formValid;
  }

  toggleMatError(showError) {
    if (showError === true) {
      this.minNumOfTrustsTarget.classList.remove('hidden');
    } else {
      this.minNumOfTrustsTarget.classList.add('hidden');
    }
  };

  toggleStaffError(showError) {
    if (showError === true) {
      this.errorsContainerStaffTarget.classList.remove('hidden');
    } else {
      this.errorsContainerStaffTarget.classList.add('hidden');
    }
  };

  toggleStudentError(showError) {
    if (showError === true) {
      this.errorsContainerStudentTarget.classList.remove('hidden');
    } else {
      this.errorsContainerStudentTarget.classList.add('hidden');
    }
  };

  showErrors() {
    this.toggleErrors(true);
  };

  hideErrors() {
    this.toggleErrors(false);
  };

  toggleErrors(showErrors) {
    if (showErrors === true) {
      this.errorsContainerStaffTarget.classList.remove('hidden');
      this.errorsContainerStudentTarget.classList.remove('hidden');
      this.minNumOfTrustsTarget.classList.remove('hidden');
    } else {
      this.errorsContainerStaffTarget.classList.add('hidden');
      this.errorsContainerStudentTarget.classList.add('hidden');
      this.minNumOfTrustsTarget.classList.add('hidden');
    }
  };

  resetNumberOfStaff() {
    this.enrolmentNumberInputStaffTarget.value = null;
  };

  resetNumberOfStudents() {
    this.enrolmentNumberInputStudentsTarget.value = null;
  };

  toggleStudentSection(showStudentSection){
    if (showStudentSection === true) {
      this.labelContainerStudentsTarget.classList.remove('hidden');
      this.enrolmentNumberContainerStudentsTarget.classList.remove('hidden');
      this.enrolmentCostContainerStudentsTarget.classList.remove('hidden');
      this.enrolmentNumberInputStudentsTarget.required = true;
    } else {
      this.labelContainerStudentsTarget.classList.add('hidden');
      this.enrolmentNumberContainerStudentsTarget.classList.add('hidden');
      this.enrolmentCostContainerStudentsTarget.classList.add('hidden');
      this.enrolmentNumberInputStudentsTarget.required = false;
    }
  };

  hideStudentSection() {
    this.toggleStudentSection(false);
  };

  showStudentSection() {
    this.toggleStudentSection(true);
  };

  async calculateStaffCost() {
    // Fetch the cost of the membership
    const response = await fetch('/memberships/calculate_staff_survey_cost.json', {
      method: 'POST',
      headers: {
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: new FormData(this.formTarget)
    });
    const parsedResponse = await response.json();

    // Update the Staff and total cost
    const cost = this._convertPenceToPounds(parsedResponse.cost);
    this.numberOfStaffCostTarget.classList.remove('text-gray-400');
    this.numberOfStaffCostTarget.innerHTML = `£${cost}`;
    this.totalCostTarget.innerHTML = `£${cost}`;

    // Enable the submit button
    this._enableSubmitButton();
  }

  async calculateStudentAndStaffCost() {
    // Fetch the cost of the student surveys
    const response = await fetch('/memberships/calculate_staff_and_student_survey_cost.json', {
      method: 'POST',
      headers: {
        'X-CSRF-Token': Rails.csrfToken()
      },
      body: new FormData(this.formTarget)
    });
    const parsedResponse = await response.json();

    // Update Staff Surveys cost
    this.numberOfStaffCostTarget.classList.remove('text-gray-400');
    this.numberOfStaffCostTarget.innerHTML = `£${this._convertPenceToPounds(parsedResponse.staffCost)}`;

    // Update Student Surveys cost
    this.numberOfStudentsCostTarget.classList.remove('text-gray-400');
    this.numberOfStudentsCostTarget.innerHTML = `£${this._convertPenceToPounds(parsedResponse.studentCost)}`;

    // Update total cost
    const totalCost = this._convertPenceToPounds(parsedResponse.staffCost + parsedResponse.studentCost)
    this.totalCostTarget.innerHTML = `£${totalCost}`;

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

  _validateMinNumberOfTargets() {
    if (this.numberOfEmployeesTarget.value < 1) {
      this.minNumOfEmployeesTarget.classList.remove('hidden');
    }
    if (this.multiAcademyTrustTarget.checked == 1 && this.numberOfTrustsTarget.value < 1) {
      this.minNumOfTrustsTarget.classList.remove('hidden');
    }
    if (this.staffAndStudentsTarget.checked == 1 && this.enrolmentNumberInputStudentsTarget.value < 1) {
      this.minNumOfStudentsTarget.classList.remove('hidden');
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

  disableSubmitButton() {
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
  resetStylesForCost() {
    // For Staff Cost
    this.numberOfStaffCostTarget.classList.add('text-gray-400');
    this.numberOfStaffCostTarget.innerHTML = '£';

    // For Student cost
    this.numberOfStudentsCostTarget.classList.add('text-gray-400');
    this.numberOfStudentsCostTarget.innerHTML = '£';

    // For total cost
    this.totalCostTarget.innerHTML = '';
  }
}
