class @Spreadsim.ResetForm

  @positions_create_succsses: ->
    $('#error_expl').hide()
    $('#new_position')[0].reset()

  @orders_create_succsses: ->
    $('#new_order')[0].reset()
    $('#order_level').val('')
