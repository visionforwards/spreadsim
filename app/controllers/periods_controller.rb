class PeriodsController < ApplicationController
  before_action :set_period, only: [:show, :edit, :update, :destroy]
  before_action :validate_admin_privileges!, only: [:set_datetime_all, :edit, :update, :destroy, :new, :create]

  def date
    @instrument = Instrument.find(params[:instrument_id])
    unless params[:quote_time]
      @period = @instrument.periods.for_date(Chronic.parse(params[:quote_date])).first_trade_of_the_day
      if !@period.respond_to?(:id)
        redirect_to instrument_path(@instrument), alert: 'No periods found for selected date'
        return
      end
      set_periods
      trading_session = handle_trading_session
      redirect_to period_path(@period.id, anchor: "last_period_date=#{trading_session.last_period_date.to_i}")
    else
      @period = @instrument.periods.for_date(Chronic.parse(params[:quote_date])).for_time(params[:quote_time])
      if !@period.respond_to?(:id)
        redirect_to instrument_path(@instrument), alert: 'No periods found for selected date'
        return
      end
      set_periods
      trading_session = handle_trading_session
      redirect_to period_path(@period.id, anchor: "last_period_date=#{trading_session.last_period_date.to_i}")
    end
  end

  def set_datetime_all
    Period.all_set_quote_datetime
    redirect_to period_path(Period.first)
  end

  # GET /periods
  # GET /periods.json
  def index
    #@periods = Period.all.includes(:instrument)
    redirect_to root_path
  end

  # GET /periods/1
  # GET /periods/1.json
  def show
    set_periods
    set_session
    @period.check_orders(current_user)
    @period.check_positions(current_user)
    @position = @period.positions.new(period_id: @period.id, user_id: current_user.id, position_type: "buy")
    @order = @period.orders.new(period_id: @period.id, user_id: current_user.id)
    @positions_open = current_user.positions.open_status.includes(:order, period: :instrument).order(created_at: :desc)
    @positions_closed = current_user.positions.closed_status.includes(:order, period: :instrument).order(updated_at: :desc)
    @orders_open = current_user.orders.open_status.includes(period: :instrument).order(created_at: :desc)
    @orders_closed = current_user.orders.closed_status.includes(period: :instrument).order(created_at: :desc)
    gon.period = @period
    gon.start_session_timestamp = (@period.quote_datetime.beginning_of_day - 1.day).to_i
    gon.end_session_timestamp = @session.last_period_date.to_i
    gon.trading_sessions_id = @session.id
  end

  # GET /periods/new
  def new
    @period = Period.new
  end

  # GET /periods/1/edit
  def edit
  end

  # POST /periods
  # POST /periods.json
  def create
    @period = Period.new(period_params)

    respond_to do |format|
      if @period.save
        format.html { redirect_to @period, notice: 'Period was successfully created.' }
        format.json { render :show, status: :created, location: @period }
      else
        format.html { render :new }
        format.json { render json: @period.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /periods/1
  # PATCH/PUT /periods/1.json
  def update
    respond_to do |format|
      if @period.update(period_params)
        format.html { redirect_to @period, notice: 'Period was successfully updated.' }
        format.json { render :show, status: :ok, location: @period }
      else
        format.html { render :edit }
        format.json { render json: @period.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /periods/1
  # DELETE /periods/1.json
  def destroy
    @period.destroy
    respond_to do |format|
      format.html { redirect_to periods_url, notice: 'Period was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_period
      @period = Period.includes(:instrument).find(params[:id])
    end

    def set_periods
      @next_day_period = @period.next_period(1.day)
      @next_hour_period = @period.next_period(1.hour)
      @next_minute_period = @period.next_period(1.minute)
      @previous_minute_period = @period.previous_period(1.minute)
      @previous_hour_period = @period.previous_period(1.hour)
      @previous_day_period = @period.previous_period(1.day)
      @next_day_first_trade_of_the_date = @period.next_day_first_trade_of_the_day
    end

    def handle_trading_session
      if params[:session_option] == 'new'
        return current_user.start_trading_session(@instrument, params[:balance], @period.quote_datetime.beginning_of_day)
      end
      if params[:session_option] == 'resume'
        old_session = current_user.resume_trading_session(@instrument)
        if old_session
          @period = @instrument.periods.where(quote_datetime: old_session.last_period_date).first
          return old_session
        end
      end
    end

    def set_session
      @session = current_user.trading_sessions.where(instrument_id: @period.instrument.id).first
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def period_params
      params.require(:period).permit(:instrument_id,
                                     :quote_date,
                                     :quote_time,
                                     :open_price,
                                     :close_price,
                                     :low_price,
                                     :high_price,
                                     :volume,
                                     :session_option,
                                     :balance)
    end
end
