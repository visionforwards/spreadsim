Given(/^there is an instrument with spread of '(.+)'$/) do |spread|
  @instrument = FactoryGirl.create(:instrument, spread: spread)
end