$(document).ready(function() {
  $(document).trigger('REINIT_CREATE_POSITION_ORDER');
});

$(document).on("REINIT_CREATE_POSITION_ORDER", function() {
  $('#position a').click(function (e) {
    e.preventDefault()
    $(this).tab('show')
  });
  $('#order a').click(function (e) {
    e.preventDefault()
    $(this).tab('show')
  });

  window.closePrice = function() {
    return Spreadsim.Simulator.last_record.close;
  }

  function invokeTriggersStopLimit() {
    $('.position-stop-at-price').val('');
    $('.position-limit-at-price').val('');
    $('.position-stop-points-away').val('');
    $('.position-limit-points-away').val('');
    $('.order-stop-at-price').val('');
    $('.order-limit-at-price').val('');
    $('.order-stop-points-away').val('');
    $('.order-limit-points-away').val('');

    $( ".position-stop-points-away" ).one( "click", function(event) {
      if($(this).val() == '') {
        $(this).val(1);
      }

      if ($('#position_position_type_buy').is(':checked')) {
        $('.position-stop-at-price').val((closePrice() - 0.0001).toFixed(5));
      }
      if ($('#position_position_type_sell').is(':checked')) {
        $('.position-stop-at-price').val((closePrice() + 0.0001).toFixed(5));
      }
    });

    $( ".position-stop-at-price" ).one( "click", function(event) {
      if($(this).val() == '') {
        $( ".position-stop-points-away" ).val(1);
        if ($('#position_position_type_buy').is(':checked')) {
          $(this).val((closePrice() - 0.0001).toFixed(5));
        }
        if ($('#position_position_type_sell').is(':checked')) {
          $(this).val((closePrice() + 0.0001).toFixed(5));
        }
      }
    });

    $( ".position-limit-points-away" ).one( "click", function(event) {
      if($(this).val() == '') {
        $(this).val(1);
      }

      if ($('#position_position_type_buy').is(':checked')) {
        $('.position-limit-at-price').val((closePrice() + 0.0001).toFixed(5));
      }
      if ($('#position_position_type_sell').is(':checked')) {
        $('.position-limit-at-price').val((closePrice() - 0.0001).toFixed(5));
      }
    });

    $( ".position-limit-at-price" ).one( "click", function(event) {
      if($(this).val() == '') {
        $( ".position-limit-points-away" ).val(1);
        if ($('#position_position_type_buy').is(':checked')) {
          $(this).val((closePrice() + 0.0001).toFixed(5));
        }
        if ($('#position_position_type_sell').is(':checked')) {
          $(this).val((closePrice() - 0.0001).toFixed(5));
        }
      }
    });

    $( ".order-stop-points-away" ).one( "click", function(event) {
      if($(this).val() == '') {
        $(this).val(1);
      }

      if ($('.order_radio_buy').is(':checked')) {
        $('.order-stop-at-price').val((closePrice() - 0.0001).toFixed(5));
      }
      if ($('.order_radio_sell').is(':checked')) {
        $('.order-stop-at-price').val((closePrice() + 0.0001).toFixed(5));
      }
    });

    $( ".order-stop-at-price" ).one( "click", function(event) {
      if($(this).val() == '') {
        $( ".order-stop-points-away" ).val(1);
        if ($('.order_radio_buy').is(':checked')) {
          $(this).val((closePrice() - 0.0001).toFixed(5));
        }
        if ($('.order_radio_sell').is(':checked')) {
          $(this).val((closePrice() + 0.0001).toFixed(5));
        }
      }
    });

    $( ".order-limit-points-away" ).one( "click", function(event) {
      if($(this).val() == '') {
        $(this).val(1);
      }

      if ($('.order_radio_buy').is(':checked')) {
        $('.order-limit-at-price').val((closePrice() + 0.0001).toFixed(5));
      }
      if ($('.order_radio_sell').is(':checked')) {
        $('.order-limit-at-price').val((closePrice() - 0.0001).toFixed(5));
      }
    });

    $( ".order-limit-at-price" ).one( "click", function(event) {
      if($(this).val() == '') {
        $( ".order-limit-points-away" ).val(1);
        if ($('.order_radio_buy').is(':checked')) {
          $(this).val((closePrice() + 0.0001).toFixed(5));
        }
        if ($('.order_radio_sell').is(':checked')) {
          $(this).val((closePrice() - 0.0001).toFixed(5));
        }
      }
    });

    return;
  }

  invokeTriggersStopLimit();

  $('#position_position_type_buy').on('change', function() {
    invokeTriggersStopLimit();
  });
  $('#position_position_type_sell').on('change', function() {
    invokeTriggersStopLimit();
  });
  if ($('.order_radio_buy').is(':checked')) {
    $('.order_level').val($('#buy_price').text());
    invokeTriggersStopLimit();
  }
  $('.order_radio_buy').on('change', function() {
    if ($('.order_radio_buy').is(':checked')) {
      $('.order_level').val($('#buy_price').text());
      invokeTriggersStopLimit();
    }
  });

  $('.order_radio_sell').on('change', function() {
    $('.order_level').val($('#sell_price').text());
    invokeTriggersStopLimit();
  });

  //Onchange-events triggers

  $('.position-stop-points-away').on('change', function() {
    if ($('#position_position_type_buy').is(':checked')) {
      $('.position-stop-at-price').val((closePrice() - ($(this).val() * 0.0001)).toFixed(5));
    }
    if ($('#position_position_type_sell').is(':checked')) {
      $('.position-stop-at-price').val((closePrice() + ($(this).val() * 0.0001)).toFixed(5));
    }
  });

  $('.position-stop-at-price').on('change', function() {
    if ($('#position_position_type_buy').is(':checked')) {
      $('.position-stop-points-away').val(((closePrice() - $(this).val()) * 10000).toFixed(1));
    }
    if ($('#position_position_type_sell').is(':checked')) {
      $('.position-stop-points-away').val((($(this).val() - closePrice()) * 10000).toFixed(1));
    }
  });

  $('.position-limit-points-away').on('change', function() {
    if ($('#position_position_type_buy').is(':checked')) {
      $('.position-limit-at-price').val((closePrice() + ($(this).val() * 0.0001)).toFixed(5));
    }
    if ($('#position_position_type_sell').is(':checked')) {
      $('.position-limit-at-price').val((closePrice() - ($(this).val() * 0.0001)).toFixed(5));
    }
  });

  $('.position-limit-at-price').on('change', function() {
    if ($('#position_position_type_buy').is(':checked')) {
      $('.position-limit-points-away').val((($(this).val() - closePrice()) * 10000).toFixed(1));
    }
    if ($('#position_position_type_sell').is(':checked')) {
      $('.position-limit-points-away').val(((closePrice() - $(this).val()) * 10000).toFixed(1));
    }
  });

  $('.order-stop-points-away').on('change', function() {
    if ($('.order_radio_buy').is(':checked')) {
      $('.order-stop-at-price').val((closePrice() - ($(this).val() * 0.0001)).toFixed(5));
    }
    if ($('.order_radio_sell').is(':checked')) {
      $('.order-stop-at-price').val((closePrice() + ($(this).val() * 0.0001)).toFixed(5));
    }
  });

  $('.order-stop-at-price').on('change', function() {
    if ($('.order_radio_buy').is(':checked')) {
      $('.order-stop-points-away').val(((closePrice() - $(this).val()) * 10000).toFixed(1));
    }
    if ($('#order_radio_sell').is(':checked')) {
      $('.order-stop-points-away').val((($(this).val() - closePrice()) * 10000).toFixed(1));
    }
  });

  $('.order-limit-points-away').on('change', function() {
    if ($('.order_radio_buy').is(':checked')) {
      $('.order-limit-at-price').val((closePrice() + ($(this).val() * 0.0001)).toFixed(5));
    }
    if ($('.order_radio_sell').is(':checked')) {
      $('.position-limit-at-price').val((closePrice() - ($(this).val() * 0.0001)).toFixed(5));
    }
  });

  $('.order-limit-at-price').on('change', function() {
    if ($('.order_radio_buy').is(':checked')) {
      $('.order-limit-points-away').val((($(this).val() - closePrice()) * 10000).toFixed(1));
    }
    if ($('.order_radio_sell').is(':checked')) {
      $('.order-limit-points-away').val(((closePrice() - $(this).val()) * 10000).toFixed(1));
    }
  });
});