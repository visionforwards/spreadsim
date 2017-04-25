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

class Period < ActiveRecord::Base
  belongs_to :instrument
  has_many :positions, dependent: :destroy
  has_many :orders, dependent: :destroy

  validates_presence_of [:instrument_id]
  validates_uniqueness_of :instrument_id, :scope => [:quote_date, :quote_time]

  scope :for_date, ->(date) { where("quote_date = ?", date) }
  scope :for_time, ->(time) { where("quote_time >= ?", time) }
  scope :for_time_backwards, ->(time) { where("quote_time <= ?", time) }
  scope :first_trade_of_the_day, -> { where("quote_time >= ?", "0:00").first }
  scope :last_trade_of_the_day, -> { where("quote_time <= ?", "23:59").last }

  #Get all periods between two periods
  scope :between,
        ->(start_period, end_period) {
          where("quote_datetime > ? AND quote_datetime < ?",
                start_period.quote_datetime, end_period.quote_datetime) }

  before_save :set_quote_datetime

  scope :get_by_datetime, ->(symbol, datetime) {
    joins(:instrument).where('instruments.name' => symbol).where(quote_datetime: datetime).first
  }

  scope :get_by_trading_session_id_datetime, ->(trading_session_id, datetime) {
    joins(instrument: :trading_sessions).where('trading_sessions.id' => trading_session_id).where(quote_datetime: datetime).order(:quote_datetime).first
  }

  def buy
    (close_price + 0.5 * spread).round(5)
  end

  def sell
    (close_price - 0.5 * spread).round(5)
  end

  def close_price_of_the_day
    last_trade = self.instrument.periods.for_date(self.quote_date).last_trade_of_the_day
    if last_trade.is_a?(Period::ActiveRecord_Relation)
      last_trade.last.close_price
    else
      last_trade.close_price
    end
  end

  def spread
    self.instrument.spread
  end

  #Get next period based on the 'time' argument, may be 1.hour or 1.day etc
  def next_period(time)
    self.instrument.periods.where("quote_datetime >= ?",
                                  self.quote_datetime + time).order(quote_datetime: :asc).first
  end

  def next_day_first_trade_of_the_day
    self.instrument.periods.where("quote_date > ?", self.quote_date).first_trade_of_the_day
  end

  def previous_period(time)
    self.instrument.periods.where("quote_datetime <= ?",
                                  self.quote_datetime - time).order(quote_datetime: :desc).first
  end

  def check_orders(user)
    if user.orders.open_status.any?
      user.orders.open_status.each do |order|
        if Period.find(order.trigger_period_id).quote_datetime <= self.quote_datetime
          Position
              .new(user_id: user.id, period_id: order.trigger_period_id, position_type: order.order_direction,
                   amount: order.amount, order_id: order.id, stop_level: order.stop_level,
                   limit_level: order.limit_level)
              .save
          order.closed = true
          order.save
        end
      end
    end
  end

  def check_positions(user)
    if user.positions.open_status.any?
      user.positions.open_status.each do |position|
        stop_period = Period.find(position.stop_trigger_position_id) if position.stop_trigger_position_id
        limit_period = Period.find(position.limit_trigger_position_id) if position.limit_trigger_position_id
        if stop_period && limit_period
          if stop_period.quote_datetime <= limit_period.quote_datetime
            if stop_period.quote_datetime <= self.quote_datetime
              position.close_position(user, stop_period)
            end
          else
            if limit_period && limit_period.quote_datetime <= self.quote_datetime
              position.close_position(user, limit_period)
            end
          end
        else
          if stop_period && stop_period.quote_datetime <= self.quote_datetime
            position.close_position(user, stop_period)
          elsif limit_period && limit_period.quote_datetime <= self.quote_datetime
            position.close_position(user, limit_period)
          end
        end
      end
    end
  end

  def self.all_set_quote_datetime
    Period.where(quote_datetime: nil).find_in_batches(batch_size: 100) do |group|
      sleep(10)
      group.each do |period|
        period.set_quote_datetime
        period.save
      end
    end
  end

  def set_quote_datetime
    unless self.quote_datetime
      datetime = self.quote_date.to_datetime + self.quote_time.seconds_since_midnight.seconds
      self.update_attribute(:quote_datetime, datetime)
    end
  end
end
