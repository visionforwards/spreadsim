When(/^I create a position with direction of '(.+)' and with amount of '(\d+)'$/) do |position_type, amount|
  @position = @initial_period.positions.create(position_type: position_type, amount: amount, user_id: @user.id)
end

When(/^I create a position with direction of '(.+)' with stop of '(.+)' and amount of '(\d+)'$/) do |position_type, stop, amount|
  @position = @initial_period.positions.create(position_type: position_type, stop_level: stop, amount: amount, user_id: @user.id)
end

When(/^I create a position with direction of '(.+)' with limit of '(.+)' and amount of '(\d+)'$/) do |position_type, limit, amount|
  @position = @initial_period.positions.create(position_type: position_type, limit_level: limit, amount: amount, user_id: @user.id)
end

Given(/^I create a position with direction of '(.+)' with stop of '(.+)' and amount of '(.+)' for current user$/) do |position_type, level, amount|
  @position = @user.positions.create(position_type: position_type, stop_level: level, amount: amount, period_id: @initial_period.id)
end

Given(/^I create a position with direction of '(.+)' with limit of '(.+)' and amount of '(.+)' for current user$/) do |position_type, level, amount|
  @position = @user.positions.create(position_type: position_type, limit_level: level, amount: amount, period_id: @initial_period.id)
end

Then(/^Position stop should be predicted in the second period$/) do
  @position.predict_stop_limit_trigger
  @position.stop_trigger_position_id.should == @period.id
end

Then(/^Position limit should be predicted in the second period$/) do
  @position.predict_stop_limit_trigger
  @position.limit_trigger_position_id.should == @period.id
end

When(/^I close position in the second period$/) do
  @position.close_position(@user, @period)
end

Then(/^Position is closed$/) do
  @position.reload
  @position.closed.should eq(true)
end

Then(/^new position type is '(.+)'$/) do |position_type|
  @position.position_type.should eq(position_type)
end

Then(/^new position is linked to the order$/) do
  @position.order_id.should eq(@order.id)
end

Then(/^new position amount is '(\d+)'$/) do |amount|
  @position.amount.should eq(amount.to_i)
end

Then(/^new position stop level is '(.+)'$/) do |stop_level|
  @position.stop_level.should eq(stop_level.to_f)
end

Then(/^new position limit level is '(.+)'$/) do |limit_level|
  @position.limit_level.should eq(limit_level.to_f)
end
