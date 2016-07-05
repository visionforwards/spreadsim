class @Spreadsim.Simulator

  @data_pool = {start_datetime: null, end_datetime: null, data: []}
  @data = []
  @default_data = []
  @current_time_position
  @current_speed = 1
  @tmp_data = {start_datetime: null, end_datetime: null, data: []}
  @speed = 1
  @paused = true
  @onDataCallback
  @last_resolution = '1'
  @last_record = null

  @bind_data_pool: ->
    window.setInterval =>
      if @need_add_data_to_pool()
        if @data_pool.end_datetime
          time = @data_pool.end_datetime
        else
          time = @current_time_position
        @get_data_pool(time+60, time+86400)
    , 1000

  @get_data_pool: (start_datetime, end_datetime)->
    $.ajax
      url: "/api/v1/chart_data/raw_history"
      dataType: 'json'
      data:
        resolution: @get_interval()
        symbol: @get_symbol()
        start_datetime: start_datetime
        end_datetime: end_datetime
      success: (data)=>
        if data && data.length > 0
          @data_pool.start_datetime = start_datetime
          @data_pool.end_datetime = end_datetime
          data.forEach (row)=>
            @data_pool.data.push(row)
          @sort_data_by_asc()
        else
          @data_pool.start_datetime = start_datetime
          @data_pool.end_datetime = end_datetime

  @need_add_data_to_pool: ->
    if @current_time_position && @data_pool.data.length < 500
      true
    else
      false

  @time: ->
    Date.parse(window.gon.period.quote_datetime)/1000

  @set_current_time: (time)->
    console.log 'set_current_time', time
    @current_time_position = time
    $(document).trigger 'CURRENT_TIME_POSITION'

  @set_default_time: ->
    unless @current_time_position
      @set_current_time(@time())

  @set_default_data: ->
    if window.gon.quotes.length > 0
      @data = window.gon.quotes
      @default_data = window.gon.quotes
      window.gon.quotes = []

  @set_default_data_if_resolution_was_changed: ->
    if @get_interval() != @last_resolution
      @get_default_data_for_resolution(@get_start_datetime_by_resolution(), @get_end_datetime_by_resolution())
      @last_resolution = @get_interval()

  @get_default_data_for_resolution: (start_datetime, end_datetime)->
    $.ajax
      url: "/api/v1/chart_data/raw_history"
      dataType: 'json'
      data:
        resolution: @get_interval()
        symbol: @get_symbol()
        start_datetime: start_datetime
        end_datetime: end_datetime
      success: (data)=>
        @push_to_chart(data)

  @get_start_datetime_by_resolution: ->
    @time()-86400

  @get_end_datetime_by_resolution: ->
    @time()+86400

  @return_and_reset_data: ->
    data = @data
    @data = []
    @last_record = data[data.length - 1]
    data

  @quotes: ->
    @set_default_data_if_resolution_was_changed()
    @set_default_time()
    @set_default_data()
    if @data.length > 0
      @to_udf(@return_and_reset_data())
    else
      {v:[], t:[], o:[], h:[], l:[], c:[], s:'no_data'}

  @to_udf: (quotes)->
    udf = {t:[], v:[], o:[], h:[], l:[], c:[], s:'ok'}
    quotes.forEach (quote)->
      udf.t.push(Date.parse(quote.quote_datetime)/1000)
      udf.v.push(quote.volume)
      udf.o.push(quote.open_price)
      udf.h.push(quote.high_price)
      udf.l.push(quote.low_price)
      udf.c.push(quote.close_price)
    udf

  @get_interval: ->
    window.tvWidget.symbolInterval().interval

  @get_interval_in_minutes: ->
    switch @get_interval()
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

  @sort_data_by_asc: ->
    @data_pool.data = @data_pool.data.sort (a, b)->
      if Date.parse(a.quote_datetime) > Date.parse(b.quote_datetime)
        return 1
      if Date.parse(a.quote_datetime) < Date.parse(b.quote_datetime)
        return -1
      return 0
    @data_pool.data

  @get_history_60: (last_record, end_datetime)->
    @data_pool.data = @data_pool.data.sort (a, b)->
      if Date.parse(a.quote_datetime) > Date.parse(b.quote_datetime)
        return 1
      if Date.parse(a.quote_datetime) < Date.parse(b.quote_datetime)
        return -1
      return 0
    data = @data_pool.data.splice(0, 1)
    if data.length == 1
      data.unshift(last_record)
      @last_record = data[data.length - 1]
    if Date.parse(data[0].quote_datetime) == Date.parse(data[1].quote_datetime)
      $('[player-plus-60]').trigger 'click'
    data

  @get_history: (last_record, end_datetime)->
    data = []
    new_data = []
    @data_pool.data.forEach (el, key)->
      if (Date.parse(el.quote_datetime)/1000) < end_datetime
        data.push(el)
      else
        new_data.push(el)
    @data_pool.data = new_data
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

  @return_and_reset_tmp_data: ->
    @set_current_time(@tmp_data.end_datetime)
    tmp_data = @tmp_data.data
    @tmp_data = {start_datetime: null, end_datetime: null, data: null}
    tmp_data

  @get_number_of_records: ->
    @current_speed

  @get_data_for_pushing: ->
    if @data_pool.data.length > 0
      data = @data_pool.data.splice(0, @get_number_of_records())
      @set_current_time(Date.parse(data[data.length - 1].quote_datetime)/1000)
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
        time:   Date.parse(quote.quote_datetime)/1000,
        open:   quote.open_price,
        close:  quote.close_price,
        high:   quote.high_price,
        low:    quote.low_price,
        volume: quote.volume
      })
    new_quotes_array

  @play: ->
    window.setInterval =>
      unless @paused
        data = @get_data_for_pushing()
        if data.length == 0
          $('[player-stop]').trigger('click')
        @push_to_chart(data)
    , 1000

  @push_to_chart: (data)->
    i = 0
    count = data.length
    while i < count
      @onDataCallback(@to_on_data_callback_format(data.slice(0, 2)), {version: 2, noData: 0})
      @set_current_time(data[0].time)
      data.shift()
      ++i

  @pause: ->
    @paused = !@paused

  @set_speed: (speed)->
    @current_speed = speed
    $(document).trigger 'CURRENT_SPEED'

  @bind_player: ->
    @bind_data_pool()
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
      date = new Date(null)
      date.setSeconds(@current_time_position)
      $('[current-time-position]').text(date.toUTCString())

    $(document).on 'click', '[player-start]', (event)=>
      event.preventDefault()
      $('[player-stop]').show()
      $('[player-start]').hide()
      @pause()
    $(document).on 'click', '[player-stop]', (event)=>
      event.preventDefault()
      $('[player-start]').show()
      $('[player-stop]').hide()
      @pause()

    $(document).on 'click', '[player-plus-60]', (event)=>
      event.preventDefault()
      @push_to_chart(@get_history_by_time(60))
    $(document).on 'click', '[player-plus-3600]', (event)=>
      event.preventDefault()
      @push_to_chart(@get_history_by_time(3600))
    $(document).on 'click', '[player-plus-86400]', (event)=>
      event.preventDefault()
      @push_to_chart(@get_history_by_time(86400))

    $(document).on 'click', '[data-set-speed]', (event)=>
      event.preventDefault()
      @set_speed($(event.currentTarget).data('set-speed'))
