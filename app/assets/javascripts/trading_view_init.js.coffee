class Spreadsim.TradingViewInit

 constructor: (container_id = 'tv_chart_container', symbol)->
  # Datafeeds.UDFCompatibleDatafeed.prototype._historyURL = "/history/#{quote_datetime}";
  TradingView.onready ->
    widget = window.tvWidget = new (TradingView.widget)(
      fullscreen: true
      symbol: symbol
      interval: '1'
      container_id: container_id
      # datafeed: new (Datafeeds.UDFCompatibleDatafeed)('https://demo_feed.tradingview.com')
      datafeed: new (Datafeeds.UDFCompatibleDatafeed)('/api/v1/chart_data', 1500, 2, 'localstore')
      library_path: '/charting_library/'
      locale: 'en'
      drawings_access:
        type: 'black'
        tools: [ { name: 'Regression Trend' } ]
      disabled_features: [ 'use_localstorage_for_settings' ]
      enabled_features: [ 'study_templates' ]
      charts_storage_url: 'http://saveload.tradingview.com'
      charts_storage_api_version: '1.1'
      client_id: 'tradingview.com'
      user_id: 'public_user_id')
