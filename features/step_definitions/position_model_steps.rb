# TODO: To refactor by buy/sell variable
When(/^I create a position with direction of buy with stop of '(.+)' and amount of '(\d+)'$/) do |stop, amount|
  @position = @initial_period.positions.create(position_type: 'buy', stop_level: stop, amount: amount, user_id: @user.id)
end

When(/^I create a position with direction of buy and amount of '(\d+)'$/) do |amount|
  @position = @initial_period.positions.create(position_type: 'buy', amount: amount, user_id: @user.id)
end

When(/^I create a position with direction of buy with limit of '(.+)' and amount of '(\d+)'$/) do |limit, amount|
  @position = @initial_period.positions.create(position_type: 'buy', limit_level: limit, amount: amount, user_id: @user.id)
end

When(/^I create a position with direction of sell with stop of '(.+)' and amount of '(\d+)'$/) do |stop, amount|
  @position = @initial_period.positions.create(position_type: 'sell', stop_level: stop, amount: amount, user_id: @user.id)
end

When(/^I create a position with direction of sell with limit of '(.+)' and amount of '(\d+)'$/) do |limit, amount|
  @position = @initial_period.positions.create(position_type: 'sell', limit_level: limit, amount: amount, user_id: @user.id)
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