class @Spreadsim.Simulator

  @data = []
  @default_data = []
  @current_time_position
  @tmp_data = {start_datetime: null, end_datetime: null, data: null}
  @speed = 1
  @paused = false
  @onDataCallback
  @last_resolution = '1'

  @time: ->
    Date.parse(window.gon.period.quote_datetime)/1000

  @set_current_time: (time)->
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
      @set_data_by_interval()
      @last_resolution = @get_interval()

  @set_data_by_interval: ->
    @data = @get_data_by_interval(@default_data, @get_interval_in_minutes())

  @get_data_by_interval: (data, interval)->
    new_data = []
    data.forEach (data, key)->
      if ((Date.parse(data.quote_datetime)/1000)%interval) == 0
        new_data.push(data)
    new_data

  @return_and_reset_data: ->
    data = @data
    @data = []
    data

  @quotes: ->
    @set_default_data_if_resolution_was_changed()
    @set_default_time()
    @set_default_data()
    if @data.length > 0
      d = @to_udf(@return_and_reset_data())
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
      when 'W'
        return 604800

  @get_symbol: ->
    window.tvWidget.options.symbol

  @get_history: (start_datetime, end_datetime)->
    $.ajax
      url: "/api/v1/chart_data/raw_history"
      dataType: 'json'
      data:
        symbol: @get_symbol()
        start_datetime: start_datetime
        end_datetime: end_datetime
      success: (data)=>
        if data.length < 2
          console.warn('For this date range nodata.')
          @set_current_time(parseInt(end_datetime))
          @current_time_position = parseInt(end_datetime)
          console.log @current_time_position
        @tmp_data =
          start_datetime: start_datetime
          end_datetime: end_datetime
          data: data

  @get_history_by_time: (seconds)->
    @get_history(@current_time_position, @current_time_position + seconds)

  @return_and_reset_tmp_data: ->
    @set_current_time(@tmp_data.end_datetime)
    tmp_data = @tmp_data.data
    @tmp_data = {start_datetime: null, end_datetime: null, data: null}
    tmp_data

  @get_data_for_pushing: ->
    if @tmp_data.data.length > 0
      data = @tmp_data.data.splice(0, @get_interval_in_minutes())
      @set_current_time(Date.parse(data[data.length - 1].quote_datetime)/1000)
      data
    else
      []

  @to_on_data_callback_format: (quotes)->
    new_quotes_array = []
    quotes.forEach (quote)->
      new_quotes_array.push({
        time:   Date.parse(quote.quote_datetime),
        open:   quote.open_price,
        close:  quote.close_price,
        high:   quote.high_price,
        low:    quote.low_price,
        volume: quote.volume
      })
    new_quotes_array

  @play: ->
    window.setInterval =>
      data = @get_data_for_pushing()
      unless @paused
        i = 0
        while i < data.length
          @onDataCallback(@to_on_data_callback_format(data.slice(0, 2)), {version: 2, noData: 0})
          data.shift()
          ++i
    , 1000

  @pause: ->
    @paused = !@paused

  @stop: ->
    console.log('stop')

  @bind_player: ->
    $(document).on 'CURRENT_TIME_POSITION', =>
      $('[current-time-position]').text(@current_time_position)

    $(document).on 'click', '[player-start]', =>
      @play()
    $(document).on 'click', '[player-stop]', =>
      @stop()
    $(document).on 'click', '[player-pause]', =>
      @pause()

    $(document).on 'click', '[player-plus-60]', =>
      @get_history_by_time(60)
    $(document).on 'click', '[player-plus-3600]', =>
      @get_history_by_time(3600)
    $(document).on 'click', '[player-plus-86400]', =>
      @get_history_by_time(86400)
