import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ['commentBox', 'comment'];

  openCommentBox() {
    this.commentBoxTarget.classList.remove('hidden');
  }

  closeCommentBox() {
    this.commentBoxTarget.classList.add('hidden');
  }

  clearComment() {
    this.commentTarget.value = '';
    this.closeCommentBox();
  }
}

