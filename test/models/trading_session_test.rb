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

require 'test_helper'

class TradingSessionTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
