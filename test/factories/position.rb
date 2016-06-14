FactoryGirl.define do
  factory :position do
    position_type 'buy'
    amount '1'
    closed false
    period
    user
  end
end