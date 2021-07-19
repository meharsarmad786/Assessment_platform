import { Controller } from 'stimulus'

export default class extends Controller {
  static values = { reverseScore: Boolean }
  static targets = ["childQuestion", "parentQuestion"]

  connect() {
    // this.parentQuestionTargets.forEach( (elem) => { elem.toggle } )
    this.parentQuestionTargets.forEach( (elem) => {
      if (elem.checked) {
        this.toggle(elem)
      }
    } )
  }

  toggle(e) {
    let answers;

    if (this.reverseScoreValue === true) {
      answers = ['agree', 'strongly_agree']
    }
    else {
      answers = ['disagree', 'strongly_disagree']
    }

    if (this.hasChildQuestionTarget) {
      if (answers.includes(e.currentTarget?.value || e.value)) {
        this.childQuestionTarget.classList.remove("hidden");
      }
      else {
        this.childQuestionTarget.classList.add("hidden");
      }
    }
  }
}