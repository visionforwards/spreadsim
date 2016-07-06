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

  @time: ->
    Date.parse(window.gon.period.quote_datetime)/1000

  @set_current_time: (time)->
    @current_time_position = time
    $(document).trigger 'CURRENT_TIME_POSITION'

  @get_time_from_last_record: ->
    if @last_record && @last_record.datetime
      Date.parse(@last_record.datetime)/1000
    else
      @time()

  @set_default_data_if_resolution_was_changed: ->
    if @get_resolution() != @last_resolution
      $('[player-stop]').trigger('click')
      @data = window.gon.resolutions[@get_resolution()]
      @set_current_time(Date.parse(@data[@data.length - 1].datetime)/1000)
      @last_resolution = @get_resolution()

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

  @get_interval_in_minutes: ->
    switch @get_resolution()
      when '1'
        return 60
      when '5'
        return 300
      when '15'
        return 900
      when '30'
        return 1800
      when '60'
        return 3600
      when '240'
        return 14400
      when 'D'
        return 86400

  @get_symbol: ->
    window.tvWidget.options.symbol

  @get_history_60: (last_record, end_datetime)->
    @data_pool = @data_pool.sort (a, b)->
      if Date.parse(a.quote_datetime) > Date.parse(b.quote_datetime)
        return 1
      if Date.parse(a.quote_datetime) < Date.parse(b.quote_datetime)
        return -1
      return 0
    data = @data_pool.splice(0, 1)
    if data.length == 1
      data.unshift(last_record)
      @last_record = data[data.length - 1]
    if Date.parse(data[0].quote_datetime) == Date.parse(data[1].quote_datetime)
      $('[player-plus-60]').trigger 'click'
    data

  @get_history: (last_record, end_datetime)->
    data = []
    new_data = []
    @data_pool.forEach (el, key)->
      if (Date.parse(el.quote_datetime)/1000) < end_datetime
        data.push(el)
      else
        new_data.push(el)
    @data_pool = new_data
    @last_record = data[data.length - 1]
    data

  @get_history_by_time: (seconds)->
    @paused = true
    if seconds == 60
      data = @get_history_60(@last_record, @current_time_position + seconds)
    else
      data = @get_history(@last_record, @current_time_position + seconds)
    @set_current_time(Date.parse(data[data.length - 1].quote_datetime)/1000)
    data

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

  @plus_one_periond: ->
    @push_next_data(@get_time_from_last_record(), 1)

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
      @render_positions(data[1])
      data.shift()
      ++i

  @pause: (val)->
    @paused = val

  @set_speed: (speed)->
    @current_speed = speed
    $(document).trigger 'CURRENT_SPEED'

  @bind_positions: ->
    @$positions = $("[data-positions]")

  @render_positions: (quote)->
    @$positions.each (key, el)=>
      position = $(el)

      position.find('[data-block-close-price]').text(parseFloat(quote.close).toFixed(5))
      position.find('[data-block-gl]').text(
        @calculate_gl(
          position.data('position-type'),
          position.data('purchase-price'),
          quote.close,
          position.data('amount')
        )
      )

  @calculate_gl: (type, purchase, close, amount)->
    switch type
      when 'buy'
        parseFloat((close - purchase) * amount * 10000).toFixed(1)
      when 'sell'
        parseFloat((purchase - close) * amount * 10000).toFixed(1)

  @bind_player: ->
    @bind_positions()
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

    $(document).on 'click', '[player-plus-60]', (event)=>
      event.preventDefault()
      $('[player-stop]').trigger('click')
      @plus_one_periond()

    $(document).on 'click', '[player-plus-3600]', (event)=>
      event.preventDefault()
      $('[player-stop]').trigger('click')
      alert('need optimize performance')
    $(document).on 'click', '[player-plus-86400]', (event)=>
      event.preventDefault()
      $('[player-stop]').trigger('click')
      alert('need optimize performance')

    $(document).on 'click', '[data-set-speed]', (event)=>
      event.preventDefault()
      @set_speed($(event.currentTarget).data('set-speed'))

    $(document).on 'click', '[end-session]', (event)=>
      event.preventDefault()

