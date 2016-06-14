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
