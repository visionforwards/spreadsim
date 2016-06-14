Given(/^there is an instrument with spread of '(.+)'$/) do |spread|
  @instrument = FactoryGirl.create(:instrument, spread: spread)
end

Given(/^there is an initial period with close price of '(.+)' at '(.+)' '(.+)'$/) do |close_price, date, time|
  @initial_period = @instrument.periods.create(close_price: close_price, quote_date: date, quote_time: time)
end

Given(/^there is a period with close price of '(.+)' at '(.+)' '(.+)'$/) do |close_price, date, time|
  @period = @instrument.periods.create(close_price: close_price, quote_date: date, quote_time: time)
end

When(/^I create an order with direction of '(.+)' with level of '(.+)' and amount of '(.+)'$/) do |order_direction, level, amount|
  @order = @initial_period.orders.create(level: level, order_direction: order_direction, amount: amount)
end

Then(/^Order type is '(.+)'$/) do |order_type|
  @order.order_type.should == order_type
end

Then(/^Order should be predicted to trigger in the second period$/) do
  @order.predict_order_trigger
  @order.trigger_period_id.should == @period.id
end
