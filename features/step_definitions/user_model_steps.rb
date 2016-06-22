Given(/^there is a user with balance of '(.+)'$/) do |balance|
  @user = User.create(balance: balance, email: 'test@test.com', password: 'password')
end

Then(/^user balance is '(.+)'$/) do |balance|
  @user.balance.should be(balance.to_f)
end
