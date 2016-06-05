$( document ).ready(function() {
  $('#position a').click(function (e) {
    e.preventDefault()
    $(this).tab('show')
  });
  $('#order a').click(function (e) {
    e.preventDefault()
    $(this).tab('show')
  });
});