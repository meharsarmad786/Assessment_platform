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

  // This is a bit of a cheat; submit the form nearby when you 'save' a
  // free text comment.
  submitForm(e) {
    // Disable the button they just clicked.
    e.currentTarget.setAttribute('disabled', true);
    // And faux-submit the form
    document.getElementById('js-save-button').click();
  }

  clearComment() {
    this.commentTarget.value = '';
    this.closeCommentBox();
  }
}

