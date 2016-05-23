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

  scope :for_date, ->(date) { where("quote_date = ?", date) }
  scope :for_time, ->(time) { where("quote_time = ?", time) }
  scope :first_trade_of_the_day, -> { where("quote_time >= ?", @opening_time).first }
  scope :last_trade_of_the_day, -> { where("quote_time <= ?", @closing_time).first }

  def buy
    open_price + 0.5 * spread
  end

  def sell
    open_price - 0.5 * spread
  end

  def spread
    self.instrument.spread
  end
end
