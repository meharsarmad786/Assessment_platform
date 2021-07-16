import { Controller } from 'stimulus'

export default class extends Controller {
  static values = { reverseScore: Boolean }

  toggle(e) {
    let answers;
    const child_question = document.getElementById(`unfolding_question_${e.currentTarget.dataset.questionId}`);

    if (this.reverseScoreValue === true) {
      answers = ['agree', 'strongly_agree']
    }
    else {
      answers = ['disagree', 'strongly_disagree']
    }

    if (answers.includes(e.currentTarget.value)) {
      child_question.classList.remove("hidden");
    }
    else {
      child_question.classList.add("hidden");
    }
  }
}