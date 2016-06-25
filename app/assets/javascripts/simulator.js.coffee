class @Spreadsim.Simulator

  @data = []
  @current_time_position
  @tmp_data = {start_datetime: null, end_datetime: null, data: null}
  @speed = 1
  @current_index = 0
  @paused

  @time: ->
    Date.parse(window.gon.period.quote_datetime)/1000

  @set_default_time: ->
    unless @current_time_position
      tvWidget.subscribe 'onDataLoaded', (x)->
        console.log("onDataLoad: " + x)
      @current_time_position = @time()

  @set_default_data: ->
    if window.gon.quotes.length > 0
      @data = window.gon.quotes
      window.gon.quotes = []

  @return_and_reset_data: ->
    data = @data
    @data = []
    data

  @quotes: ->
    @set_default_time()
    @set_default_data()
    if @data.length > 0
      d = @to_udf(@return_and_reset_data())
      console.log d
      d
    else
      {v:[], t:[], o:[], h:[], l:[], c:[], s:'no_data'}

  @to_udf: (quotes)->
    udf = {t:[], v:[], o:[], h:[], l:[], c:[], s:'ok'}
    quotes.forEach (qoute)->
      udf.t.push(Date.parse(qoute.quote_datetime)/1000)
      udf.v.push(qoute.volume)
      udf.o.push(qoute.open_price)
      udf.h.push(qoute.high_price)
      udf.l.push(qoute.low_price)
      udf.c.push(qoute.close_price)
    udf

  @get_interval: ->
    window.tvWidget.options.interval

  @get_interval_in_minutes: ->
    switch @get_interval()
      when '1'
        return 60
      when '5'
        return 300
      when '15'
        return 900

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
        @tmp_data = 
          start_datetime: start_datetime
          end_datetime: end_datetime
          data: data

  @get_history_by_time: (seconds)->
    @get_history(@current_time_position, @current_time_position + seconds)

  @return_and_reset_tmp_data: ->
    console.log 'return_and_reset_tmp_data'
    @current_time_position = @tmp_data.end_datetime
    tmp_data = @tmp_data.data
    @tmp_data = {start_datetime: null, end_datetime: null, data: null}
    tmp_data

  @get_data_for_pushing: ->
    if @tmp_data.data.length < @get_interval_in_minutes()
      @return_and_reset_tmp_data()
    else
      data = @tmp_data.data.slice(@current_index, @get_interval_in_minutes())
      console.log data.length
      @current_index = @current_index + @get_interval_in_minutes()
      data

  @play: ->
    window.setInterval =>
      unless @paused
        @data = @get_data_for_pushing().reverse()
    , 1000
    



