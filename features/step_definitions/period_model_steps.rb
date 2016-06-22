Given(/^there is an initial period with close price of '(.+)' at '(.+)' '(.+)'$/) do |close_price, date, time|
  @initial_period = @instrument.periods.create(close_price: close_price, quote_date: date, quote_time: time)
end

Given(/^there is a period with close price of '(.+)' at '(.+)' '(.+)'$/) do |close_price, date, time|
  @period = @instrument.periods.create(close_price: close_price, quote_date: date, quote_time: time)
end

When (/^I check positions in the second period$/) do
  @period.check_positions(@user)
end