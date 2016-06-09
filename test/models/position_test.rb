# == Schema Information
#
# Table name: positions
#
#  id            :integer          not null, primary key
#  user_id       :integer
#  position_type :integer
#  amount        :integer
#  period_id     :integer
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  closed        :boolean          default("false")
#  order_id      :integer
#

require 'test_helper'

class PositionTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
