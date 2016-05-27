# == Schema Information
#
# Table name: instruments
#
#  id           :integer          not null, primary key
#  name         :string
#  short_name   :string
#  description  :string
#  exchange     :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  spread       :float
#  default_date :date
#

require 'test_helper'

class InstrumentTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
