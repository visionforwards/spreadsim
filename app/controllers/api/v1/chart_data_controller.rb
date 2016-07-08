class Api::V1::ChartDataController < ApplicationController

  before_action :set_quotes, only: [:raw_history, :history]
  def tw_config
    config = {
      "supports_search":true,
      "supports_group_request":false,
      "supports_marks":false,
      "supports_timescale_marks":false,
      "supports_time":true,
      "exchanges":[
        {"value":"","name":"All Exchanges","desc":""},
        {"value":"XETRA","name":"XETRA","desc":"XETRA"},
        {"value":"NSE","name":"NSE","desc":"NSE"},
        {"value":"NasdaqNM","name":"NasdaqNM","desc":"NasdaqNM"},
        {"value":"NYSE","name":"NYSE","desc":"NYSE"},
        {"value":"CDNX","name":"CDNX","desc":"CDNX"},
        {"value":"Stuttgart","name":"Stuttgart","desc":"Stuttgart"}
      ],
      "symbolsTypes":[
        {"name":"All types","value":""},
        {"name":"Stock","value":"stock"},
        {"name":"Index","value":"index"},
        {"name":"Forex","value":"forex"}
      ],
      "supportedResolutions": StockQuoteService::RESOLUTIONS,
      "intraday_multipliers": StockQuoteService::INTRADAY
    }
    render text: MultiJson.dump(config)
  end

  def symbols
    sym = {
      "name": params[:symbol],
      "exchange-traded":"NYSE",
      "exchange-listed":"NYSE",
      "timezone": "UTC",
      "minmov": 1,
      "minmov2": 0,
      "pricescale": 100000,
      "pointvalue": 1,
      "session": "0930-1630",
      "has_intraday": true,
      "has_no_volume": false,
      "ticker": params[:symbol],
      "description": params[:symbol],
      "type": "forex",
      "supportedResolutions": StockQuoteService::RESOLUTIONS,
      "intraday_multipliers": StockQuoteService::INTRADAY
    }
    render text: MultiJson.dump(sym)
  end

  def raw_history_by_count
    quotes = Instrument.find_by_name(params[:symbol]).quotes.where(
      resolution: params[:resolution]
    ).where('datetime >= ?', Time.zone.at(params[:from].to_i)).limit(params[:count]).order('datetime ASC')
    render json: MultiJson.dump(quotes.map {|quote|
      {
        datetime: quote.datetime,
        open: quote.open,
        close: quote.close,
        high: quote.high,
        low: quote.low,
        volume: quote.volume
      }
    })
  end

  def raw_history
    render json: MultiJson.dump(
      StockQuoteService.new(@quotes).to_filter_params)
  end

  def history
    render text: MultiJson.dump(StockQuoteService.new(@quotes).to_udf)
  end

  def set_quotes
    @quotes = Quote.by_instrument_name_resolution(
      params[:symbol], params[:resolution]
    ).between(
      Time.zone.at(params[:from].to_i),
      Time.zone.at(params[:to].to_i)
    ).order('datetime ASC')
  end
end
