class OrdersController < ApplicationController
  before_action :set_order, only: [:show, :edit, :update, :destroy]

  # GET /orders
  # GET /orders.json
  def index
    @orders = current_user.orders
  end

  # GET /orders/1
  # GET /orders/1.json
  def show
  end

  # GET /orders/new
  def new
    @order = Order.new
  end

  # GET /orders/1/edit
  def edit
  end

  # POST /orders
  # POST /orders.json
  def create
    period_id = Period.find(params[:order][:period_id]
      ).instrument.periods.where(
      quote_datetime: Time.at(params[:order][:datetime].to_i)).first.id
    @order = current_user.orders.new(order_params.merge(period_id: period_id))

    respond_to do |format|
      if @order.save
        format.html { redirect_to period_url(@order.period), notice: 'Order was successfully created.' }
        format.json { render :show, status: :created, location: @order }
        format.js
      else
        format.html { redirect_to period_url(@order.period) }
        format.json { render json: @order.errors, status: :unprocessable_entity }
        format.js
      end
    end
  end

  # PATCH/PUT /orders/1
  # PATCH/PUT /orders/1.json
  def update
    respond_to do |format|
      if @order.update(order_params)
        format.html { redirect_to @order, notice: 'Order was successfully updated.' }
        format.json { render :show, status: :ok, location: @order }
      else
        format.html { render :edit }
        format.json { render json: @order.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /orders/1
  # DELETE /orders/1.json
  def destroy
    @order.destroy
    respond_to do |format|
      format.html { redirect_to period_url(period), notice: 'Order was successfully destroyed.' }
      format.json { head :no_content }
      format.js
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_order
      @order = current_user.orders.find(params[:id])
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def order_params
      params.require(:order).permit(:user_id, :period_id, :level, :amount, :closed, :order_direction,
                                    :trigger_period_id, :stop_level, :limit_level, :trading_session_id)
    end
end
