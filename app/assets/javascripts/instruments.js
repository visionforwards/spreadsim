var ready;
ready = function() {
  $(function() {
    $('#datepicker').datepicker();
  });
}
$(document).on('turbolinks:load', ready);