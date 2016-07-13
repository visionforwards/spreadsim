class TradingSessionsController < ApplicationController

  protect_from_forgery except: [:update_last_period_date]

  def update_last_period_date
    ts = TradingSession.find(params[:id])
    ts.update_attributes(last_period_date: Time.at(params[:last_period_date].to_i))
    head :ok
  end
end
