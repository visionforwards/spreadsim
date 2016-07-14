class Spreadsim.TradingViewInit

 constructor: (container_id = 'tv_chart_container', symbol)->

  TradingView.onready ->
    config =
      fullscreen: false
      height: 649.5
      width: '100%'
      symbol: symbol
      interval: window.gon.trading_session.resolution
      container_id: container_id
      # datafeed: new (Datafeeds.UDFCompatibleDatafeed)('/api/v1/chart_data', 10000, 2, 'html')
      datafeed: new (Datafeeds.UDFCompatibleDatafeed)('/api/v1/chart_data', 750, 2, 'localstore')
      library_path: '/charting_library/'
      locale: 'en'
      drawings_access:
        type: 'black'
        tools: [ { name: 'Regression Trend' } ]
      disabled_features: [ 'use_localstorage_for_settings', 'timeframes_toolbar' ]
      enabled_features: [ 'study_templates' ]
      charts_storage_url: 'http://saveload.tradingview.com'
      charts_storage_api_version: '1.1'
      client_id: 'tradingview.com'
      user_id: 'public_user_id'

    if window.gon.trading_session.state
      config.saved_data = JSON.parse(window.gon.trading_session.state)

    widget = window.tvWidget = new (TradingView.widget)(config)

    widget.onChartReady ->
      Spreadsim.State.widget = widget
      window.setInterval ->
        Spreadsim.State.save()
      , 1000
      true
