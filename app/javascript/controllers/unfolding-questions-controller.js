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

    console.log(e)
    console.log(e.currentTarget.dataset.questionId)
    console.log("answers:", answers)
    console.log("target value:", e.currentTarget.value)
    console.log("is reverse score:", this.reverseScoreValue)

    if (answers.includes(e.currentTarget.value)) {
      // toggle the related questions
      child_question.classList.remove("hidden");
    }
    else {
      child_question.classList.add("hidden");

    }


    // check if question is reversed
    // check if neg answers
    // toggle related questions
  }
}