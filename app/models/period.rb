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
          where("case when #{start_period.quote_date} = #{end_period.quote_date}
            then (quote_date = '#{start_period.quote_date}' AND quote_time > '#{start_period.quote_time}' AND quote_time <= '#{end_period.quote_time}') end
           OR case when #{start_period.quote_date}<#{end_period.quote_date}
            then (quote_date > '#{start_period.quote_date}' AND quote_date < '#{end_period.quote_date}') end
           OR case when #{start_period.quote_date}<#{end_period.quote_date}
            then (quote_date = '#{end_period.quote_date}' AND quote_time <= '#{end_period.quote_time}') end") }

   before_save :set_quote_datetime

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
    if time == 1.day
      nearest = self.instrument.periods.where("quote_date = ?", self.quote_date + time).for_time(self.quote_time).first
      date_shift = 0
      #If we dont have any periods in this day, lets fast forward to the next day, if its a weekend or holiday +1 day
      #until next business day found within the range of 10 days
      while nearest.nil? || !nearest.respond_to?(:id)
        date_shift += 1
        if date_shift == 10
          return nil
        end
        nearest = self.instrument.periods.where("quote_date = ?", self.quote_date + date_shift.days)
                      .for_time(self.quote_time).first
      end
      return nearest
    end
    nearest = self.instrument.periods.for_date(self.quote_date).for_time(self.quote_time + time).first
    unless nearest
      date_shift = 0
      while nearest.nil? || !nearest.respond_to?(:id)
        date_shift += 1
        if date_shift == 10
          return nil
        end
        nearest = self.instrument.periods.for_date(self.quote_date + date_shift.days).first_trade_of_the_day
      end
    end
    nearest
  end

  def next_day_first_trade_of_the_day
    self.instrument.periods.where("quote_date > ?", self.quote_date).first_trade_of_the_day
  end

  def previous_period(time)
    if time == 1.day
      nearest = self.instrument.periods.where("quote_date = ?", self.quote_date - time)
                    .for_time_backwards(self.quote_time).last
      date_shift = 0
      #If we dont have any periods in this day, lets rewind to the previous day, if its a weekend or holiday -1 day
      #until previous business day found within the range of 10 days
      while nearest.nil? || !nearest.respond_to?(:id)
        date_shift += 1
        if date_shift == 10
          return nil
        end
        nearest = self.instrument.periods.where("quote_date = ?", self.quote_date - date_shift.days)
                      .for_time_backwards(self.quote_time).last
      end
      return nearest
    end
    nearest = self.instrument.periods.for_date(self.quote_date).for_time_backwards(self.quote_time - time).last
    unless nearest
      date_shift = 0
      while nearest.nil? || !nearest.respond_to?(:id)
        date_shift += 1
        if date_shift == 10
          return nil
        end
        nearest = self.instrument.periods.where("quote_date = ?", self.quote_date - date_shift.days)
                      .last_trade_of_the_day
      end
    end
    nearest
  end

  def check_orders(orders, user)
    if orders.any?
      orders.each do |order|

        if DateTime.parse("#{order.period.quote_date} #{order.period.quote_time}") <
            DateTime.parse("#{self.quote_date} #{self.quote_time}")

          create_positions_between_periods(user, order, order.period, self)

        #If user rewinds the market to period before period order was created in, destroy the order
        elsif DateTime.parse("#{order.period.quote_date} #{order.period.quote_time}") >
            DateTime.parse("#{self.quote_date} #{self.quote_time}")
          order.destroy
        end
      end
    end
  end

  def self.all_set_quote_datetime
    Period.all.each do |period|
      period.touch
      period.save
    end
  end

  private
  def set_quote_datetime
    self.quote_datetime = self.quote_date.to_datetime + self.quote_time.seconds_since_midnight.seconds
  end
  def create_positions_between_periods(user, order, start_period, end_period)
    self.instrument.periods.between(start_period, end_period).each do |period|
      #If Order direction is 'buy' and Order type is 'stop' and Period 'buy' price is more than Order level
      if order.order_direction == 'buy' && order.order_type == 'stop' && period.buy > order.level
        Position.new(user_id: user.id, period_id: end_period.id, position_type: 'buy', amount: order.amount, order_id: order.id).save
        order.closed = true
        order.save
        return
      end

      #If Order direction is 'buy' and Order type is 'limit' and Period 'buy' price is less than Order level
      if order.order_direction == 'buy' && order.order_type == 'limit' && period.buy < order.level
        Position.new(user_id: user.id, period_id: end_period.id, position_type: 'buy', amount: order.amount, order_id: order.id).save
        order.closed = true
        order.save
        return
      end

      #If Order direction is 'sell' and Order type is 'stop' and Period 'sell' price is less than Order level
      if order.order_direction == 'sell' && order.order_type == 'stop' && period.sell < order.level
        Position.new(user_id: user.id, period_id: end_period.id, position_type: 'sell', amount: order.amount, order_id: order.id).save
        order.closed = true
        order.save
        return
      end

      #If Order direction is 'sell' and Order type is 'limit' and Period 'sell' price is more than Order level
      if order.order_direction == 'sell' && order.order_type == 'limit' && period.sell > order.level
        Position.new(user_id: user.id, period_id: end_period.id, position_type: 'sell', amount: order.amount, order_id: order.id).save
        order.closed = true
        order.save
        return
      end
    end
  end
end
