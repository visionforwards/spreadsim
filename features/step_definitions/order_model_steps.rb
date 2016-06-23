When(/^I create an order with direction of '(.+)' with level of '(.+)' and amount of '(.+)'$/) do |order_direction, level, amount|
  @order = Order.create(user_id: @user.id, level: level.to_f, order_direction: order_direction, amount: amount.to_i,
                        period_id: @initial_period.id)
end

Then(/^Order type is '(.+)'$/) do |order_type|
  @order.order_type.should == order_type
end

Then(/^Order should be predicted to trigger in the second period$/) do
  @order.trigger_period_id.should == @period.id
end

Given(/^there is an order with direction of '(.+)' and level of '(.+)' and amount of '(.+)' for current user$/) do |direction, level, amount|
  @order = Order.create(user_id: @user.id, order_direction: direction, level: level.to_f, amount: amount.to_i,
                         period_id: @initial_period.id)
end

Given(/^there is an order with direction of '(.+)' with level of '(.+)' and amount of '(.+)' and stop level of '(.+)' for current user$/) do |direction, level, amount, stop_level|
  @order = Order.create(user_id: @user.id, order_direction: direction, level: level.to_f, amount: amount.to_i,
                        period_id: @initial_period.id, stop_level: stop_level)
end

Given(/^there is an order with direction of '(.+)' with level of '(.+)' and amount of '(.+)' and limit level of '(.+)' for current user$/) do |direction, level, amount, limit_level|
  @order = Order.create(user_id: @user.id, order_direction: direction, level: level.to_f, amount: amount.to_i,
                        period_id: @initial_period.id, limit_level: limit_level)
end

When(/^I check orders in the second period$/) do
  @period.check_orders(@user)
end

Then(/^Order is closed$/) do
  @order.reload
  @order.closed.should eq(true)
end

Then(/^new position from order is opened$/) do
  @position = @order.position
  @position.closed.should eq(false)
end