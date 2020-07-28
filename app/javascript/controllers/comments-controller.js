import { Controller } from "stimulus";

export default class extends Controller {
  static targets = ['commentBox', 'comment'];

  openCommentBox() {
    // Find other comment boxes and close them
    document.querySelectorAll('[data-controller=comments]').forEach((commentBox) => {
      this.application.getControllerForElementAndIdentifier(commentBox, 'comments').closeCommentBox();
    });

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

