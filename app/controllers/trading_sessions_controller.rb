class TradingSessionsController < ApplicationController

  protect_from_forgery except: [:update_last_period_date, :update_resolution]

  before_action :set_trading_session, only: [:show, :update_last_period_date, :update_resolution, :update_state]

  def show
    @period = Period.where('quote_datetime >= ?', @trading_session.last_period_date).order(:quote_datetime).first

    @position = Position.new(
      period_id: @period.try(:id),
      user_id: current_user.id,
      trading_session_id: @trading_session.id,
      position_type: "buy"
    )
    @order = Order.new(
      period_id: @period.try(:id),
      user_id: current_user.id,
      trading_session_id: @trading_session.id
    )

    @positions_open   = @trading_session.positions.open_status.includes(:order, period: :instrument).order(created_at: :desc)
    @positions_closed = @trading_session.positions.closed_status.includes(:order, period: :instrument).order(updated_at: :desc)
    @orders_open      = @trading_session.orders.open_status.includes(period: :instrument).order(created_at: :desc)

    gon.trading_session = @trading_session
    gon.start_session_timestamp = (@trading_session.start_period_date.beginning_of_day - 1.day).to_i
    gon.end_session_timestamp = @trading_session.last_period_date.to_i
  end

  def update_last_period_date
    @trading_session.update_attributes(last_period_date: Time.at(params[:last_period_date].to_i))
    head :ok
  end

  def update_resolution
    @trading_session.update_attributes(resolution: params[:resolution])
    head :ok
  end

  def update_state
    @trading_session.update_attributes(state: params[:state].to_s)
    head :ok
  end

  private

    def set_trading_session
      @trading_session = current_user.trading_sessions.where(id: params[:id]).first
      raise ActiveRecord::RecordNotFound unless @trading_session
    end
end
