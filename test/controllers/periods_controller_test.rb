require 'test_helper'

class PeriodsControllerTest < ActionController::TestCase
  setup do
    @period = periods(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:periods)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create period" do
    assert_difference('Period.count') do
      post :create, period: { close_price: @period.close_price, high_price: @period.high_price, instrument_id: @period.instrument_id, low_price: @period.low_price, open_price: @period.open_price, quote_date: @period.quote_date, quote_time: @period.quote_time, volume: @period.volume }
    end

    assert_redirected_to period_path(assigns(:period))
  end

  test "should show period" do
    get :show, id: @period
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @period
    assert_response :success
  end

  test "should update period" do
    patch :update, id: @period, period: { close_price: @period.close_price, high_price: @period.high_price, instrument_id: @period.instrument_id, low_price: @period.low_price, open_price: @period.open_price, quote_date: @period.quote_date, quote_time: @period.quote_time, volume: @period.volume }
    assert_redirected_to period_path(assigns(:period))
  end

  test "should destroy period" do
    assert_difference('Period.count', -1) do
      delete :destroy, id: @period
    end

    assert_redirected_to periods_path
  end
end
