$(document).ready(function() {
  //  Auto size the text area
  $('#textarea-container').on('change keyup keydown paste cut', 'textarea', function (){
    $('#textarea-container').height(0).height(this.scrollHeight);
  }).find( 'textarea' ).change();

  // Auto size the number input
  $('#number-field-container').on('change keyup keydown paste cut load', 'input', function (){
    let numberLength = $(this).val().length;
    const NUMS_WIDTH = 10;
    if (numberLength < 1) {
      numberLength = 1
    }
    const widthRequired = numberLength * NUMS_WIDTH;
    $(this).width(0).width(widthRequired);
  }).find( 'input' ).change();

  $('#number-field-container').click(function() {
    $('#self_assessment_gender_pay_gap').focus();
  });
});