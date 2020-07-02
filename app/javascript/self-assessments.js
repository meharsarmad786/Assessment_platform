const MEDIUM_SCREEN_BREAKPOINT = 768;

$(document).on("turbolinks:load", function() {
  //  Auto size the text area
  $('#js-textarea-container').on('change keyup keydown paste cut', 'textarea', function (){
    const screenWidth = window.innerWidth;
    // The screen width changes the CSS affecting the text-area so different
    // elements need to be modified for different screen widths.
    if (screenWidth < MEDIUM_SCREEN_BREAKPOINT) {
      $('#organisation_reason_for_signup').height(0).height(this.scrollHeight);
    } else {
      $('#js-textarea-container').height(0).height(this.scrollHeight);
    }
  }).find( 'textarea' ).change();

  // Auto size the number input
  $('#js-number-field-container').on('change keyup keydown paste cut load', 'input', function (){
    const screenWidth = window.innerWidth;
    // numsWidth is the width of the number character.
    // On mobile we use a smaller font than on desktop.
    const numsWidth = screenWidth < MEDIUM_SCREEN_BREAKPOINT ? 8 : 9;
    let numberLength = $(this).val().length;
    if (numberLength < 1) {
      numberLength = 1;
    }
    const widthRequired = numberLength * numsWidth;
    $(this).width(0).width(widthRequired);
  }).find( 'input' ).change();

  $('#js-number-field-container').click(function() {
    $('#self_assessment_gender_pay_gap').focus();
  });
});
