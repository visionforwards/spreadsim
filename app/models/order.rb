# == Schema Information
#
# Table name: orders
#
#  id          :integer          not null, primary key
#  user_id     :integer
#  position_id :integer
#  level       :float            default("0.0")
#  amount      :integer          default("0")
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  closed      :boolean          default("false")
#

class Order < ActiveRecord::Base
  belongs_to :position
  belongs_to :user

  validates :amount, numericality: { greater_than: 0, less_than: 101 }
  validates_presence_of :level
  validates_presence_of :position_id
  validates_presence_of :user_id

  def order_type

  end
end
