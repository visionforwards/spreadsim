# == Schema Information
#
# Table name: periods
#
#  id            :integer          not null, primary key
#  instrument_id :integer
#  quote_date    :date
#  quote_time    :time
#  open_price    :float
#  close_price   :float
#  low_price     :float
#  high_price    :float
#  volume        :float
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#

class Period < ActiveRecord::Base
  belongs_to :instrument

  validates_presence_of [:instrument_id]
  validates_uniqueness_of :instrument_id, :scope => [:quote_date, :quote_time]

  scope :for_date, ->(date) { where("quote_date = ?", date) }
  scope :for_time, ->(time) { where("quote_time >= ?", time) }
  scope :for_time_backwards, ->(time) { where("quote_time <= ?", time) }
  scope :first_trade_of_the_day, -> { where("quote_time >= ?", "2000-01-01 9:30".to_time).first }
  scope :last_trade_of_the_day, -> { where("quote_time <= ?", "2000-01-01 16:30".to_time).last }

  def buy
    open_price + 0.5 * spread
  end

  def sell
    open_price - 0.5 * spread
  end

  def close_price_of_the_day
    last_trade = self.instrument.periods.for_date(self.quote_date).last_trade_of_the_day
    puts "!!!!!!!!!!!!!!!!!!"
    puts "!!!!!!!!!!!!!!!!!!"
    puts "!!!!!!!!!!!!!!!!!!"
    last_trade.each do |trade|
      puts trade.quote_time
    end
    if last_trade.is_a?(Period::ActiveRecord_Relation)
      raise 'Hello'
      last_trade.first.close_price
    else
      last_trade.close_price
    end
  end

  def spread
    self.instrument.spread
  end

  def next_period(time)
    if time == 1.day
      nearest = self.instrument.periods.where("quote_date = ?", self.quote_date + time).for_time(self.quote_time).first
      date_shift = 0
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
end
