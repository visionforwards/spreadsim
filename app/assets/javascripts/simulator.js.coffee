class @Spreadsim.Simulator

  @data = []

  @time: ->
    Date.parse(window.gon.period.quote_datetime)/1000

  @set_default_data: ->
    if window.gon.bars.length > 0
      @data = window.gon.bars
      window.gon.bars = []

  @return_and_reset_data: ->
    data = @data
    @data = []
    data

  @bars: ->
    @set_default_data()
    if @data.length > 0
      @to_udf(@return_and_reset_data())
    else
      {v:[], t:[], o:[], h:[], l:[], c:[], s:'no_data'}

  @to_udf: (bars)->
    udf = {t:[], v:[], o:[], h:[], l:[], c:[], s:'ok'}
    bars.forEach (qoute)->
      udf.t.push(Date.parse(qoute.quote_datetime)/1000)
      udf.v.push(qoute.volume)
      udf.o.push(qoute.open_price)
      udf.h.push(qoute.high_price)
      udf.l.push(qoute.low_price)
      udf.c.push(qoute.close_price)
    udf
