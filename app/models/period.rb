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

  @opening_time = "9:30".to_time
  @closing_time = "16:30".to_time

  scope :for_date, ->(date) { where("quote_date >= ? and quote_date <= ?", date, date + 1.year) }
  scope :for_time, ->(time) { where("quote_time >= ?", time) }
  scope :first_trade_of_the_day, -> { where("quote_time >= ?", @opening_time).first }
  scope :last_trade_of_the_day, -> { where("quote_time <= ?", @closing_time).last }

  def buy
    open_price + 0.5 * spread
  end

  def sell
    open_price - 0.5 * spread
  end

  def spread
    self.instrument.spread
  end

  def next_period(time)
    self.instrument.periods.for_date(self.quote_date).for_time(self.quote_time + time).limit(1).first
  end

  def previous_period(time)
    past_date = self.instrument.periods.where("quote_date <= ?", self.quote_date)
    if past_date
      past_date.order(quote_date: :desc).where("quote_time < ?", self.quote_time - time).limit(1).first
    end
  end
end
