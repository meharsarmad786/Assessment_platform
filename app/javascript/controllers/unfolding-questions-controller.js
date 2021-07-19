import { Controller } from 'stimulus'

export default class extends Controller {
  static values = { reverseScore: Boolean }
  static targets = ["childQuestion", "parentQuestion"]

  connect(e) {
    this.parentQuestionTargets.forEach( (elem) => { console.log(elem) } )
  }

  toggle(e) {
    let answers;

    if (this.reverseScoreValue === true) {
      answers = ['agree', 'strongly_agree']
    }
    else {
      answers = ['disagree', 'strongly_disagree']
    }

    if (answers.includes(e.currentTarget.value)) {
      this.childQuestionTarget.classList.remove("hidden");
    }
    else {
      this.childQuestionTarget.classList.add("hidden");
    }
  }
}