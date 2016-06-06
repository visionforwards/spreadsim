$( document ).ready(function() {
  $('#position a').click(function (e) {
    e.preventDefault()
    $(this).tab('show')
  });
  $('#order a').click(function (e) {
    e.preventDefault()
    $(this).tab('show')
  });

  if ($('.order_radio_buy').is(':checked')) {
    $('.order_level').val($('#buy_price').text());
  }
  $('.order_radio_buy').on('change', function() {
    if ($('.order_radio_buy').is(':checked')) {
      $('.order_level').val($('#buy_price').text());
    }
  });

  $('.order_radio_sell').on('change', function() {
    $('.order_level').val($('#sell_price').text());
  });
});