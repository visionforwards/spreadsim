$( document ).ready(function() {
  $("#positions").on("mouseover", function () {
    $( ".position-close" ).show();
  });

  $("#positions").on("mouseout", function () {
    $(".position-close" ).hide();
  });
});