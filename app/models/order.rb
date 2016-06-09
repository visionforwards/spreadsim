# == Schema Information
#
# Table name: orders
#
#  id              :integer          not null, primary key
#  user_id         :integer
#  period_id       :integer
#  level           :float            default("0.0")
#  amount          :integer          default("0")
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  closed          :boolean          default("false")
#  order_direction :integer          default("0")
#

class Order < ActiveRecord::Base
  belongs_to :period
  belongs_to :user

  has_one :order

  validates :amount, numericality: {greater_than: 0, less_than: 101}
  validates_presence_of :level
  validates_presence_of :period_id
  validates_presence_of :user_id

  enum order_direction: [:buy, :sell]

  scope :closed_status, -> { where("closed = true") }
  scope :open_status, -> { where("closed = false") }

  def order_type
    if self.order_direction == 'buy'
      if self.level > self.period.close_price
        return 'stop'
      end
      if self.level < self.period.close_price
        return 'limit'
      end
    else
      if self.level > self.period.close_price
        return 'limit'
      end
      if self.level < self.period.close_price
        return 'stop'
      end
    end
  end
end
