# == Schema Information
#
# Table name: positions
#
#  id                        :integer          not null, primary key
#  user_id                   :integer
#  position_type             :integer
#  amount                    :integer
#  period_id                 :integer
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  closed                    :boolean          default(FALSE)
#  order_id                  :integer
#  stop_level                :float
#  limit_level               :float
#  stop_trigger_position_id  :integer
#  limit_trigger_position_id :integer
#  gl                        :float
#  close_price               :float
#  closed_at                 :datetime
#

class Position < ActiveRecord::Base
  belongs_to :user
  belongs_to :period
  belongs_to :order
  belongs_to :trading_session

  validates :amount, numericality: {greater_than: 0, less_than: 101}
  validates :stop_level, numericality: { greater_than: 0, allow_nil: true }
  validates :limit_level, numericality: { greater_than: 0, allow_nil: true }
  validates_presence_of :position_type
  validates_presence_of :user_id
  validates_presence_of :period_id

  attr_accessor :datetime

  enum position_type: [:buy, :sell]

  scope :closed_status, -> { where(closed: true) }
  scope :open_status, -> { where(closed: false) }

  # before_save :predict_stop_limit_trigger

  def close_position(user, period)
    user.trading_sessions
        .where(instrument_id: period.instrument.id)
        .first
        .change_balance(self.predicted_g_l(period))

    self.closed = true
    self.gl = predicted_g_l(period)
    self.close_price = period.close_price
    self.closed_at = period.quote_datetime
    self.save
  end

  def auto_close_position(user, period)
    user.trading_sessions
      .where(instrument_id: period.instrument.id)
      .first
      .change_balance(auto_calculate_g_l(period))

    self.update_attributes({
      closed: true,
      gl: auto_calculate_g_l(period),
      close_price: price_for_auto_closing(period),
      closed_at: period.quote_datetime
    })
  end

  def auto_calculate_g_l(period)
    price = price_for_auto_closing(period)
    if position_type == 'buy'
      (price - purchase_price.round(5)) * amount * 10000
    end

    if position_type == 'sell'
      (purchase_price.round(5) - price) * amount * 10000
    end
  end

  def price_for_auto_closing(period)
    if stop_level && position_type == 'buy' && period.low_price < stop_level
      Rails.logger.info("############ position_type: #{position_type}, period.low_price: #{period.low_price} < stop_level: #{stop_level}")
      return stop_level
    end
    if stop_level && position_type == 'sell' && period.high_price > stop_level
      Rails.logger.info("############ position_type: #{position_type}, period.low_price: #{period.high_price} > stop_level: #{stop_level}")
      return stop_level
    end
    if limit_level && position_type == 'buy' && period.high_price > limit_level
      Rails.logger.info("############ position_type: #{position_type}, period.high_price: #{period.high_price} > stop_level: #{limit_level}")
      return limit_level
    end
    if limit_level && position_type == 'sell' && period.low_price < limit_level
      Rails.logger.info("############ position_type: #{position_type}, period.low_price: #{period.low_price} < stop_level: #{limit_level}")
      return limit_level
    end
  end

  def purchase_price
    #If Position is created via Order - show Order level, else show buy/sell price depending on Position type
    if self.order
      self.order.level.round(5)
    else
      if self.position_type == 'buy'
        self.period.buy.round(5)
      else
        self.period.sell.round(5)
      end
    end
  end

  def predicted_g_l(period)
    case self.position_type
      when 'buy'
        (period.close_price.round(5) - self.purchase_price.round(5)) * self.amount * 10000
      when 'sell'
        (self.purchase_price.round(5) - period.close_price.round(5)) * self.amount * 10000
      else
        ''
    end
  end

  def predict_stop_limit_trigger
    if self.stop_level
      if self.position_type == 'buy'
        period = self.period.instrument.periods
                     .where("close_price < ? AND quote_datetime > ?", self.stop_level, self.period.quote_datetime)
                     .order(quote_datetime: "ASC").first
        self.stop_trigger_position_id = period.id if period
      else
        period = self.period.instrument.periods
                     .where("close_price > ? AND quote_datetime > ?", self.stop_level, self.period.quote_datetime)
                     .order(quote_datetime: "ASC").first
        self.stop_trigger_position_id = period.id if period
      end
    end

    if self.limit_level
      if self.position_type == 'buy'
        period = self.period.instrument.periods
                     .where("close_price > ? AND quote_datetime > ?", self.limit_level, self.period.quote_datetime)
                     .order(quote_datetime: "ASC").first
        self.limit_trigger_position_id = period.id if period
      else
        period = self.period.instrument.periods
                     .where("close_price < ? AND quote_datetime > ?", self.limit_level, self.period.quote_datetime)
                     .order(quote_datetime: "ASC").first
        self.limit_trigger_position_id = period.id if period
      end
    end
  end

  def self.predict_all
    Position.open_status.where(stop_trigger_position_id: nil).find_in_batches(batch_size: 100) do |group|
      group.each do |position|
        position.predict_stop_limit_trigger
        position.save
      end
    end

    Position.open_status.where(limit_trigger_position_id: nil).find_in_batches(batch_size: 100) do |group|
      group.each do |position|
        position.save
      end
    end
  end
end
