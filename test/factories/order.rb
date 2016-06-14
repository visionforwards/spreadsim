FactoryGirl.define do
  factory :order do
    amount ''
    level '1'
    period
    user_id '1'
    order_direction ''
    trigger_period_id nil
  end
end