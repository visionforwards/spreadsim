class @Spreadsim.Simulator

  @data = []
  @data_pool = []
  @current_time_position
  @current_speed = 1
  @paused = true
  @onDataCallback
  @last_resolution
  @last_record
  @queue

  @get_session_id: ->
    window.gon.trading_session.id

  @time: ->
    Date.parse(window.gon.trading_session.start_period_date)/1000

  @set_current_time: (timestamp)->
    @set_anchor_last_period_date(timestamp)
    @current_time_position = timestamp
    $(document).trigger 'CURRENT_TIME_POSITION'

  @get_time_from_last_record: ->
    if @last_record && @last_record.datetime
      Date.parse(@last_record.datetime)/1000
    else
      @time()

  @set_default_data_if_resolution_was_changed: ->
    if @get_resolution() != @last_resolution
      @update_resolution()
      $('[player-stop]').trigger('click')
      @data = @get_history()
      @set_current_time(Date.parse(@data[@data.length - 1].datetime)/1000)
      @last_resolution = @get_resolution()

  @get_history: ->
    $.ajax
      url: '/api/v1/chart_data/raw_history'
      data:
        symbol: @get_symbol()
        resolution: @get_resolution()
        from: @get_from_time_for_history()
        to: @get_to_time_for_history()
      async: false
      success: (data)=>
        @data = data
    @data

  @get_from_time_for_history: ->
    window.gon.start_session_timestamp

  @get_to_time_for_history: ->
    if @time() == @get_time_from_last_record()
      hash = window.location.hash.substring(1)
      if hash.indexOf('last_period_date=') == 0
        parseInt(hash.split('=')[1])
      else
        window.gon.end_session_timestamp
    else
      @get_time_from_last_record()

  @set_anchor_last_period_date: (timestamp)->
    window.location.hash = "last_period_date=#{timestamp}"

  @return_and_reset_data: ->
    data = @data
    @data = []
    @last_record = data[data.length - 1]
    data

  @quotes: ->
    @set_default_data_if_resolution_was_changed()
    if @data.length > 0
      @to_udf(@return_and_reset_data())
    else
      {v:[], t:[], o:[], h:[], l:[], c:[], s:'no_data'}

  @to_udf: (quotes)->
    udf = {t:[], v:[], o:[], h:[], l:[], c:[], s:'ok'}
    quotes.forEach (quote)->
      udf.t.push(Date.parse(quote.datetime)/1000)
      udf.v.push(quote.volume)
      udf.o.push(quote.open)
      udf.h.push(quote.high)
      udf.l.push(quote.low)
      udf.c.push(quote.close)
    udf

  @get_resolution: ->
    window.tvWidget.symbolInterval().interval

  @get_symbol: ->
    window.tvWidget.options.symbol

  @get_number_of_records: ->
    @current_speed

  @get_data_for_pushing: ->
    if @data_pool.length > 0
      data = @data_pool.splice(0, @get_number_of_records())
      @set_current_time(Date.parse(data[data.length - 1].datetime)/1000)
      if @last_record
        data.unshift(@last_record)
      @last_record = data[data.length - 1]
      data
    else
      []

  @to_on_data_callback_format: (quotes)->
    new_quotes_array = []
    quotes.forEach (quote)->
      new_quotes_array.push({
        time:   Date.parse(quote.datetime),
        open:   quote.open,
        close:  quote.close,
        high:   quote.high,
        low:    quote.low,
        volume: quote.volume
      })
    new_quotes_array

  @plus_candles: (candles)->
    @push_next_data(@get_time_from_last_record(), candles)

  @push_next_data: (from, count)->
    @queue = true
    $.ajax
      url: "/api/v1/chart_data/raw_history_by_count"
      dataType: 'json'
      data:
        resolution: @get_resolution()
        symbol: @get_symbol()
        from: from
        count: ++count
      success: (data)=>
        @push_to_chart(data)
        @last_record = data[data.length - 1]
        @set_current_time(Date.parse(@last_record.datetime)/1000)

  @get_datetime_for_pool: ->
    if @data_pool.length == 0
      @get_time_from_last_record()
    else
      Date.parse(@data_pool[@data_pool.length - 1].datetime)/1000

  @check_data_pool: ->
    if @data_pool.length < 30
      $.ajax
        url: "/api/v1/chart_data/raw_history_by_count"
        dataType: 'json'
        data:
          resolution: @get_resolution()
          symbol: @get_symbol()
          from: @get_datetime_for_pool()
          count: 90
        success: (data)=>
          data.forEach (row, index)=>
            if index != 0 && @data_pool.length > 0
              @data_pool.push(row)
            else if @data_pool.length == 0
              @data_pool.push(row)

  @play: ->
    window.setInterval =>
      unless @paused
        @check_data_pool()
        data = @get_data_for_pushing()
        if data.length > 0
          @push_to_chart(data)
      else
        @data_pool = []
    , 1000

  @push_to_chart: (data)->
    i = 0
    count = data.length
    while i < count && data.length >=2
      @onDataCallback(@to_on_data_callback_format(data.slice(0, 2)), {version: 2, noData: 0})
      @process_positions(data[1])
      @process_orders(data[1])
      data.shift()
      ++i
    @update_last_period_date()

  @pause: (val)->
    @paused = val

  @set_speed: (speed)->
    @current_speed = speed
    $(document).trigger 'CURRENT_SPEED'

  @bind_positions: ->
    @$positions = $("[data-positions]")

  @process_positions: (quote)->
    @$positions.each (key, el)=>
      $position = $(el)
      @trigger_position($position, quote)

      $position.find('[data-block-close-price]').text(parseFloat(quote.close).toFixed(5))
      $position.find('[data-block-gl]').text(
        @calculate_gl(
          $position.data('position-type'),
          $position.data('purchase-price'),
          quote.close,
          $position.data('amount')
        )
      )

  @trigger_position: ($position, quote)->
    position_type = $position.data('position-type')
    position_id = $position.data('position-id')
    stop_level = $position.find('[data-stop-level]').data('stop-level')
    limit_level = $position.find('[data-limit-level]').data('limit-level')
    # console.log position_type, quote.low, '<', stop_level
    if stop_level && position_type == 'buy' && quote.low < stop_level
      @close_position_by_datetime(position_id, Date.parse(quote.datetime)/1000, 'automatically')

    # console.log position_type, quote.high, '>', stop_level
    if stop_level && position_type == 'sell' && quote.high > stop_level
      @close_position_by_datetime(position_id, Date.parse(quote.datetime)/1000, 'automatically')

    # console.log position_type, quote.high, '>', limit_level
    if limit_level && position_type == 'buy' && quote.high > limit_level
      @close_position_by_datetime(position_id, Date.parse(quote.datetime)/1000, 'automatically')

    # console.log position_type, quote.low, '<', limit_level
    if limit_level && position_type == 'sell' && quote.low < limit_level
      @close_position_by_datetime(position_id, Date.parse(quote.datetime)/1000, 'automatically')

  @bind_orders: ->
    @$orders = $("[data-order-id]")

  @process_orders: (quote)->
    @$orders.each (key, el)=>
      order = $(el)
      order_direction_type = order.data('order-direction-type')
      level = order.data('order-level')
      spread = order.data('spread')
      if order_direction_type == 'buy_stop'
        if quote.close > @get_buy_close_price(level, spread)
          @trigger_order(quote, order.data('order-id'))
      else if order_direction_type == 'buy_limit'
        if quote.close < @get_buy_close_price(level, spread)
          @trigger_order(quote, order.data('order-id'))
      else if order_direction_type == 'sell_limit'
        if quote.close < @get_sell_close_price(level, spread)
          @trigger_order(quote, order.data('order-id'))
      else if order_direction_type == 'sell_stop'
        if quote.close > @get_sell_close_price(level, spread)
          @trigger_order(quote, order.data('order-id'))

  @close_position_by_datetime: (position_id, datetime, type_of_close)->
    $.ajax
      url: "/positions/#{position_id}/close_position_by_datetime"
      dataType: 'script'
      type: 'POST'
      data:
        symbol: @get_symbol()
        datetime: datetime
        type_of_close: type_of_close
        position:
          trading_session_id: @get_session_id()

  @get_buy_close_price: (level, spread)->
    level - 0.5 * spread

  @get_sell_close_price: (level, spread)->
    level + 0.5 * spread

  @trigger_order: (quote, order_id)->
    $.ajax
      url: "/positions/create_by_order"
      dataType: 'script'
      type: 'POST'
      data:
        symbol: @get_symbol()
        datetime: quote.datetime
        order_id: order_id

  @calculate_gl: (type, purchase, close, amount)->
    switch type
      when 'buy'
        parseFloat((close - purchase) * amount * 10000).toFixed(1)
      when 'sell'
        parseFloat((purchase - close) * amount * 10000).toFixed(1)

  @update_resolution: ->
    $.ajax
      url: "/trading_sessions/#{@get_session_id()}/update_resolution"
      type: 'POST'
      data:
        resolution: @get_resolution()

  @update_last_period_date: ->
    $.ajax
      url: "/trading_sessions/#{@get_session_id()}/update_last_period_date"
      type: 'POST'
      data:
        last_period_date: @current_time_position

  @bind_positions_block: ->
    if $('[data-position-id]').length > 0
      $('[positions-available]').show()
      $('[no-positions-found]').hide()
    else
      $('[no-positions-found]').show()
      $('[positions-available]').hide()

  @bind_orders_block: ->
    if $('[data-order-id]').length > 0
      $('[orders-available]').show()
      $('[no-orders-found]').hide()
    else
      $('[no-orders-found]').show()
      $('[orders-available]').hide()  

  @bind_positions_closed: ->
    if $('[closed-position-id]').length > 0
      $('[positions-closed-available]').show()
      $('[no-positions-closed-found]').hide()
    else
      $('[no-positions-closed-found]').show()
      $('[positions-closed-available]').hide()

  @bind_form_create_position: ->
    $(document).on "click", '#new_position .btn-default', ()=>
      $('[name="position[datetime]"]').val(@get_time_from_last_record())

  @bind_form_create_order: ->
    $(document).on "click", '#new_order .btn-default', ()=>
      $('[name="order[datetime]"]').val(@get_time_from_last_record())

  @set_balance: (balance)->
    $('[balance]').text(balance)

  @bind_player: ->
    @bind_form_create_position()
    @bind_form_create_order()
    @bind_positions_block()
    @bind_orders_block()
    @bind_positions_closed()
    @bind_positions()
    @bind_orders()
    @play()
    $('[player-stop]').hide()

    $(document).on 'CURRENT_SPEED', =>
      if @current_speed == 1
        text = 'x 1.0'
      else if @current_speed == 5
        text = 'x 2.0'
      else if @current_speed == 15
        text = 'x 3.0'
      else
        text = 'x ?'
      $('[current-speed]').text(text)

    $(document).on 'CURRENT_TIME_POSITION', =>
      date = new Date(@current_time_position * 1000)
      $('[current-time-position]').text(date.toUTCString())

    $(document).on 'click', '[player-start]', (event)=>
      event.preventDefault()
      $('[player-stop]').show()
      $('[player-start]').hide()
      @pause(false)

    $(document).on 'click', '[player-stop]', (event)=>
      event.preventDefault()
      $('[player-start]').show()
      $('[player-stop]').hide()
      @pause(true)

    $(document).on 'click', '[player-plus-1]', (event)=>
      event.preventDefault()
      $('[player-stop]').trigger('click')
      @plus_candles(1)

    $(document).on 'click', '[player-plus-10]', (event)=>
      event.preventDefault()
      $('[player-stop]').trigger('click')
      @plus_candles(10)

    $(document).on 'click', '[data-set-speed]', (event)=>
      event.preventDefault()
      @set_speed($(event.currentTarget).data('set-speed'))

    $(document).on 'click', '[end-session]', (event)=>
      event.preventDefault()

    $(document).on 'click', '[data-close-position]', (event)=>
      event.preventDefault()
      position_id = $(event.currentTarget).data('close-position')
      @close_position_by_datetime(position_id, @get_time_from_last_record(), 'manual')
