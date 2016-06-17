# == Schema Information
#
# Table name: orders
#
#  id                :integer          not null, primary key
#  user_id           :integer
#  period_id         :integer
#  level             :float            default("0.0")
#  amount            :integer          default("0")
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  closed            :boolean          default("false")
#  order_direction   :integer          default("0")
#  trigger_period_id :integer
#  stop_level        :float
#  limit_level       :float
#

require 'test_helper'

class OrderTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
