# == Schema Information
#
# Table name: orders
#
#  id                :integer          not null, primary key
#  user_id           :integer
#  period_id         :integer
#  level             :float            default(0.0)
#  amount            :integer          default(0)
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  closed            :boolean          default(FALSE)
#  order_direction   :integer          default(0)
#  trigger_period_id :integer
#  stop_level        :float
#  limit_level       :float
#

class Order < ActiveRecord::Base
  belongs_to :period
  belongs_to :user
  belongs_to :trading_session

  has_one :position

  attr_accessor :datetime

  validates :amount, numericality: {greater_than: 0, less_than: 101}
  validates_presence_of :level
  validates_presence_of :period_id
  validates_presence_of :user_id
  validates_with OrderStopLevelValidator
  validates_with OrderLimitLevelValidator

  enum order_direction: [:buy, :sell]

  scope :closed_status, -> { where("closed = true") }
  scope :open_status, -> { where("closed = false") }

  before_save :predict_order_trigger

  def order_direction_type
    if self.order_direction == 'buy'
      if self.level > self.period.close_price
        return 'buy_stop'
      end
      if self.level < self.period.close_price
        return 'buy_limit'
      end
    else
      if self.level > self.period.close_price
        return 'sell_limit'
      end
      if self.level < self.period.close_price
        return 'sell_stop'
      end
    end
  end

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

  def predict_order_trigger
    unless self.trigger_period_id
      if self.order_direction == 'buy' && self.order_type == 'stop'
        period = self.period.instrument.periods
            .where("close_price > ? AND quote_datetime > ?",
            (self.level - 0.5 * self.period.instrument.spread), self.period.quote_datetime)
            .order(quote_datetime: "ASC").first
        self.trigger_period_id = period.id if period
      end
      if self.order_direction == 'buy' && self.order_type == 'limit'
        period = self.period.instrument.periods
            .where("close_price < ? AND quote_datetime > ?",
            (self.level - 0.5 * self.period.instrument.spread), self.period.quote_datetime)
            .order(quote_datetime: "ASC").first
        self.trigger_period_id = period.id if period
      end
      if self.order_direction == 'sell' && self.order_type == 'stop'
        period = self.period.instrument.periods
            .where("close_price < ? AND quote_datetime > ?",
            (self.level + 0.5 * self.period.instrument.spread), self.period.quote_datetime)
            .order(quote_datetime: "ASC").first
        self.trigger_period_id = period.id if period
      end
      if self.order_direction == 'sell' && self.order_type == 'limit'
        period = self.period.instrument.periods
            .where("close_price > ? AND quote_datetime > ?",
            (self.level + 0.5 * self.period.instrument.spread), self.period.quote_datetime)
            .order(quote_datetime: "ASC").first
        self.trigger_period_id = period.id if period
      end
    end
  end

  def self.predict_all
    Order.open_status.where(trigger_period_id: nil).find_in_batches(batch_size: 100) do |group|
      group.each do |order|
        order.predict_order_trigger
      end
    end
  end
end
