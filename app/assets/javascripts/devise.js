$( document ).ready(function() {
  if($('#login-wrapper').length) {
    $('#login-wrapper').removeClass('login-wrapper');
    $('body').addClass('login-wrapper');
  }
});