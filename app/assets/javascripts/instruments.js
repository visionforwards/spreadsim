var ready;
ready = function() {
  $(function() {
    $('#datepicker').datepicker();
  });
  $( "#session-option-new" ).change(function() {
    if ($('#session-option-new').is(':checked')) {
      $("#datepicker").prop('disabled', false);
      $("#balance").prop('disabled', false);
    }
  });

  $( "#session-option-resume" ).change(function() {
    if ($('#session-option-resume').is(':checked')) {
      $("#datepicker").prop('disabled', true);
      $("#balance").prop('disabled', true);
    }
  });
}
$(document).on('turbolinks:load', ready);