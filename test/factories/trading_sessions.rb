# == Schema Information
#
# Table name: trading_sessions
#
#  id                :integer          not null, primary key
#  user_id           :integer
#  instrument_id     :integer
#  start_balance     :float
#  balance           :float
#  start_period_date :datetime
#  last_period_date  :datetime
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#

FactoryGirl.define do
  factory :trading_session do
    user nil
    instrument nil
    start_balance 1.5
    balance 1.5
    start_period_date "2016-07-12 19:16:35"
    last_period_date "2016-07-12 19:16:35"
  end
end
