import { Controller } from "stimulus"

export default class extends Controller {
  static targets = [
    'costPerEmployee',
    'form',
    'minNumOfEmployees',
    'minNumOfStudents',
    'minNumOfTrusts',
    'multiAcademyTrust',
    'nonMaintainedSchool',
    'numberOfStaffCost',
    'numberOfStudentsCost',

    'numberOfStudentsMobileInput',
    'numberOfStudentsRow',
    'numberOfTrusts',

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
  };

  onClickSurveyingChoiceRadioButtonStaffOnly(event) {
    event.preventDefault();
    this.resetNumberOfStaff();
    this.resetNumberOfStudents();
    this.hideStudentSection();
  };

  onInputEnrolmentNumberInputStaff() {
    this.hideErrors();
  };

  onInputEnrolmentNumberInputStudents() {
    this.hideErrors();
  };

  onClickCalculateCostButton(event) {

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
    } else {
      this.errorsContainerStaffTarget.classList.add('hidden');
      this.errorsContainerStudentTarget.classList.add('hidden');
    }
  };

  resetNumberOfStaff() {
    this.enrolmentNumberInputStaffTarget.value = undefined;
  };

  resetNumberOfStudents() {
    this.enrolmentNumberInputStudentsTarget.value = undefined;
  };

  toggleStudentSection(showStudentSection){
    if (showStudentSection === true) {
      this.labelContainerStudentsTarget.classList.remove('hidden');
      this.enrolmentNumberContainerStudentsTarget.classList.remove('hidden');
      this.enrolmentCostContainerStudentsTarget.classList.remove('hidden');
    } else {
      this.labelContainerStudentsTarget.classList.add('hidden');
      this.enrolmentNumberContainerStudentsTarget.classList.add('hidden');
      this.enrolmentCostContainerStudentsTarget.classList.add('hidden');
    }
  };

  hideStudentSection() {
    this.toggleStudentSection(false);
  };

  showStudentSection() {
    this.toggleStudentSection(true);
  };

  toggleNumberOfStudentsSection(showStudentSection){

  };

  onCalculateButtonClick() {

    // check if MAT is selected, validation show/hide

    // check which radio button is selected
    // if staff only
    // remove required field from student number input
    // hide validation error for students
    // validate staff number input
    // calculate staff staff cost
    // calculate total

    // if staff and students
    // both fields are required
    // validate both input fields
    // calculate total



    // calculate on for staff

    this.validateNumOfStaff();
    this.validateNumOfStudents();
    this.validateNumOfTrusts();
  }

  // onClickSurveyingChoiceRadioButtonStaffOnly() {
  //   this.toggleStaffError(false);
  //   this.toggleStudentRow();
  //   this.calculateStaffCost();
  // }

  // onClickSurveyingChoiceRadioButtonStaffAndStudents() {
  //   // if validateNumOfStudents is false
  // }

  validateNumOfStaff() {
    return this.numberOfEmployeesTarget.value < 1;
  }

  validateNumOfStudents() {
    if (this.staffAndStudentsTarget.checked == 1 && this.enrolmentNumberInputStudentsTarget.value < 1) {
      this.minNumOfStudentsTarget.classList.remove('hidden');
    }
  }

  validateNumOfTrusts() {
    if (this.multiAcademyTrustTarget.checked == 1 && this.numberOfTrustsTarget.value < 1) {
      this.minNumOfTrustsTarget.classList.remove('hidden');
    }
  }

  toggleStaffError(boolean) {
    if (boolean) {
      this.minNumOfEmployeesTarget.classList.remove('hidden');
    } else {
      this.minNumOfEmployeesTarget.classList.add('hidden');
    }
  }

  toggleStudentsError(valid) {
    if (valid) {
      this.minNumOfEmployeesTarget.classList.remove('hidden');
    } else {
      this.minNumOfEmployeesTarget.classList.add('hidden');
    }
  }

  toggleStudentError(valid) {
    if (valid) {
      this.minNumOfStudentsTargetTarget.classList.remove('hidden');
    } else {
      this.minNumOfStudentsTargetTarget.classList.add('hidden');
    }
  }

  toggleTrustError(valid) {
    if (valid) {
      this.minNumOfTrustsTargetTarget.classList.remove('hidden');
    } else {
      this.minNumOfTrustsTargetTarget.classList.add('hidden');
    }
  }

  toggleStudentRow() {
    if (this.staffOnlyTarget.checked == 1) {
      this.whatsIncludedStaffAndStudentsTargets.forEach((el) => el.classList.add('hidden'));
      this.whatsIncludedStaffOnlyTargets.forEach((el) => el.classList.remove('hidden'));
      this.numberOfStudentsLabelTargets.forEach((el) => el.classList.add('hidden'));
      this.numberOfStaffLabelTargets.forEach((el) => el.classList.add('text-left'));
      this.whatsIncludedStaffAndStudentsTarget.classList.add('hidden');
      this.whatsIncludedStaffOnlyTarget.classList.remove('hidden');

      this.enrolmentNumberInputStudentsTarget.classList.add('hidden');
      this.numberOfStudentsCostTarget.classList.add('hidden');
      this.enrolmentNumberInputStudentsTarget.required = false;
    } else if (this.staffAndStudentsTarget.checked == 1) {
      this.whatsIncludedStaffAndStudentsTargets.forEach((el) => el.classList.remove('hidden'));
      this.whatsIncludedStaffOnlyTargets.forEach((el) => el.classList.add('hidden'));
      this.numberOfStudentsRowTargets.forEach((el) => el.classList.remove('hidden'));
      this.numberOfStudentsLabelTargets.forEach((el) => el.classList.remove('hidden'));
      this.whatsIncludedStaffAndStudentsTarget.classList.remove('hidden');
      this.whatsIncludedStaffOnlyTarget.classList.add('hidden');

      this.enrolmentNumberInputStudentsTarget.classList.remove('hidden');
      this.numberOfStudentsCostTarget.classList.remove('hidden');
      this.enrolmentNumberInputStudentsTarget.required = true;
    }
  }












  // When a user clicks the calculate cost button, a request is made to
  // the server for the price and then the page is updated with the response.
  async calculateCost(event) {
    event.preventDefault();

    const numberOfTrusts = this.numberOfTrustsTarget.value;
    const numberOfEmployees = this.numberOfEmployeesTarget.value;
    const numberOfStudents = this.enrolmentNumberInputStudentsTarget.value;

    if (this._formInvalid(numberOfTrusts, numberOfEmployees, numberOfStudents)) {
      this._validateMinNumberOfTargets();
      this._hideMinNumOfEmployeesMessage();
      this._resetStylesForTotalCost();
      this._disableSubmitButton();

      return;
    }

    this._hideMinNumOfEmployeesMessage();

    if (this.staffOnlyTarget.checked == 1) {
      this.calculateStaffCost(event);
    }
    if (this.staffAndStudentsTarget.checked == 1) {
      this.calculateStudentAndStaffCost(event);
    }
    return;
  }

  // Form is invalid if we're missing any of the values!
  _formInvalid(numberOfTrusts, numberOfEmployees, numberOfStudents) {
    return ((this.multiAcademyTrustTarget.checked == 1 && numberOfTrusts < 1) ||
      (this.staffAndStudentsTarget.checked == 1 && numberOfStudents < 1) ||
      numberOfEmployees < 1);
  }

  async calculateStaffCost(event) {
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

  async calculateStudentAndStaffCost(event) {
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

  async hideStudentRow(event) {
    event.preventDefault();

    if (this.staffOnlyTarget.checked == 1) {
      this.whatsIncludedStaffAndStudentsTargets.forEach((el) => el.classList.add('hidden'));
      this.whatsIncludedStaffOnlyTargets.forEach((el) => el.classList.remove('hidden'));
      this.numberOfStudentsLabelTargets.forEach((el) => el.classList.add('hidden'));
      this.numberOfStaffLabelTargets.forEach((el) => el.classList.add('text-left'));
    }
    this.whatsIncludedStaffAndStudentsTarget.classList.add('hidden');
    this.whatsIncludedStaffOnlyTarget.classList.remove('hidden');

    this.enrolmentNumberInputStudentsTarget.classList.add('hidden');
    this.numberOfStudentsCostTarget.classList.add('hidden');
    this.enrolmentNumberInputStudentsTarget.required = false;

    // Recalculate new total cost (only Staff Survey)
    this.calculateCost(event);
  }

  async showStudentRow(event) {
    event.preventDefault();

    if (this.staffAndStudentsTarget.checked == 1) {
      this.whatsIncludedStaffAndStudentsTargets.forEach((el) => el.classList.remove('hidden'));
      this.whatsIncludedStaffOnlyTargets.forEach((el) => el.classList.add('hidden'));
      this.numberOfStudentsRowTargets.forEach((el) => el.classList.remove('hidden'));
      this.numberOfStudentsLabelTargets.forEach((el) => el.classList.remove('hidden'));
    }
    this.whatsIncludedStaffAndStudentsTarget.classList.remove('hidden');
    this.whatsIncludedStaffOnlyTarget.classList.add('hidden');

    this.enrolmentNumberInputStudentsTarget.classList.remove('hidden');
    this.numberOfStudentsCostTarget.classList.remove('hidden');
    this.enrolmentNumberInputStudentsTarget.required = true;

    // Recalculate new total cost (Staff & Student Surveys)
    this.calculateCost(event);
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

  _hideMinNumOfEmployeesMessage() {
    if (this.numberOfEmployeesTarget.value >= 1) {
      // Number of employees
      this.minNumOfEmployeesTargets.forEach((el) => el.classList.add('hidden'));
    }

    if (this.multiAcademyTrustTarget.checked != 1 || (this.multiAcademyTrustTarget.checked == 1 && this.numberOfTrustsTarget.value >= 1)) {
      // Number of trusts
      this.minNumOfTrustsTarget.classList.add('hidden');
    }

    if (this.staffAndStudentsTarget.checked != 1 || this.enrolmentNumberInputStudentsTarget.value >= 1) {
      // Number of students
      this.minNumOfStudentsTargets.forEach((el) => el.classList.add('hidden'));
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
    this.numberOfStaffCostTarget.classList.add('text-gray-400');
    this.numberOfStaffCostTarget.innerHTML = '£';
  }
}
