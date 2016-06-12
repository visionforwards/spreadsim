# == Schema Information
#
# Table name: periods
#
#  id             :integer          not null, primary key
#  instrument_id  :integer
#  quote_date     :date
#  quote_time     :time
#  open_price     :float
#  close_price    :float
#  low_price      :float
#  high_price     :float
#  volume         :float
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  quote_datetime :datetime
#

require 'test_helper'

class PeriodTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
