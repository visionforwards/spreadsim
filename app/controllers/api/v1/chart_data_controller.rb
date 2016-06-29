class Api::V1::ChartDataController < ApplicationController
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
      "supportedResolutions":["1","5","15","30","60","240","D","W"],
      "intraday_multipliers": ["1","5","15","30","60","240"]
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
      "supported_resolutions":["1","5","15","30","60","240","D","W"],
      "intraday_multipliers": ["1","5","15","30","60","240"]
    }
    render text: MultiJson.dump(sym)
  end

  def raw_history
    periods = Instrument.find_by_name(params[:symbol]).periods.between(
      Time.zone.at(params[:start_datetime].to_i),
      Time.zone.at(params[:end_datetime].to_i)
    ).map do |period|
      {
        quote_datetime: period.quote_datetime,
        close_price: period.close_price,
        open_price: period.open_price,
        high_price: period.high_price,
        low_price: period.low_price,
        volume: period.volume
      }
    end
    render json: MultiJson.dump(periods)
  end

  def history
    render text: MultiJson.dump(StockQuoteService.new(
      Period.between(
        Time.zone.at(params[:from].to_i),
        Time.zone.at(params[:to].to_i)
      ).order('quote_datetime DESC')
    ).resolutions(params[:resolution]).to_udf)
  end
end
