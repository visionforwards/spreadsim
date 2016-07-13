# == Schema Information
#
# Table name: trading_sessions
#
#  id                :integer          not null, primary key
#  user_id           :integer
#  instrument_id     :integer
#  start_balance     :float
#  balance           :float
#  start_period_date :datetime
#  last_period_date  :datetime
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#

class TradingSession < ActiveRecord::Base
  belongs_to :user
  belongs_to :instrument

  validates :balance, numericality: {greater_than: 0}

  before_create :set_start_balance

  def set_start_balance
    self.start_balance = self.balance
  end

  def change_balance(amount)
    self.balance += amount
    return nil if amount < 0 && self.balance <= 0
    self.save
  end
end
