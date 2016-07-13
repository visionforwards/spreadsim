class PositionsController < ApplicationController
  before_action :set_position, only: [:show, :edit, :update, :destroy, :close, :close_position_by_datetime]

  def close
    @period = Period.find(params[:period_id])
    @position.close_position(current_user, @period)
    redirect_to period_path(@period)
  end

  def close_position_by_datetime
    @period = Period.get_by_datetime(
      params[:symbol], Time.at(params[:datetime].to_i))
    @session = current_user.trading_sessions.where(instrument_id: @period.instrument.id).first
    @position.close_position(current_user, @period)
  end

  # GET /positions
  # GET /positions.json
  def index
    @positions = current_user.positions
  end

  # GET /positions/1
  # GET /positions/1.json
  def show
  end

  # GET /positions/new
  def new
    @position = Position.new
  end

  # GET /positions/1/edit
  def edit
  end

  # POST /positions
  # POST /positions.json
  def create
    if position_params[:user_id].to_i != current_user.id
      redirect_to :root, alert: 'Hacking attempt detected. Incident is reported'
      return
    end

    period_id = Period.find(params[:position][:period_id]).instrument.periods.where(quote_datetime: Time.at(params[:position][:datetime].to_i)).first.id
    @position = Position.new(position_params.merge(period_id: period_id))
    @period = @position.period

    respond_to do |format|
      if @position.save
        format.html { redirect_to period_path(@period), notice: 'Position was successfully created.' }
        format.json { render :show, status: :created, location: @position }
        format.js
      else
        format.html { redirect_to period_path(@period), alert: @position.errors }
        format.json { render json: @position.errors, status: :unprocessable_entity }
        format.js
      end
    end
  end

  # PATCH/PUT /positions/1
  # PATCH/PUT /positions/1.json
  def update
    respond_to do |format|
      if @position.update(position_params)
        format.html { redirect_to @position, notice: 'Position was successfully updated.' }
        format.json { render :show, status: :ok, location: @position }
      else
        format.html { render :edit }
        format.json { render json: @position.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /positions/1
  # DELETE /positions/1.json
  def destroy
    @period = @position.period
    @position.destroy
    respond_to do |format|
      format.html { redirect_to period_path(@period), notice: 'Position was successfully destroyed.' }
      format.json { head :no_content }
      format.js
    end
  end

  def create_by_order
    ActiveRecord::Base.transaction do
      @period = Period.get_by_datetime(params[:symbol], params[:datetime])
      @order = Order.where(id: params[:order_id]).where(closed: false).first
      if @period.present? && @order.present?
        @position = current_user.positions.create!({
          order_id:      @order.id,
          period_id:     @period.id,
          position_type: @order.order_direction,
          amount:        @order.amount,
          stop_level:    @order.stop_level,
          limit_level:   @order.limit_level
        })
        @order.update_attributes(closed: true)
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_position
      @position = current_user.positions.includes(:period).find(params[:id])
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def position_params
      params.require(:position).permit(:user_id, :position_type, :amount, :period_id, :closed, :order_id, :stop_level,
                                       :limit_level, :stop_trigger_position_id, :limit_trigger_position_id, :gl,
                                       :close_price, :closed_at)
    end
end
