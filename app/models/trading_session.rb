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

  has_many :positions
  has_many :orders

  validates :balance, numericality: {greater_than: 0}

  before_create :set_start_balance
  before_create :set_last_period_date
  after_initialize :set_default_resolution

  def set_start_balance
    self.start_balance = self.balance
  end

  def set_last_period_date
    self.last_period_date = self.start_period_date
  end

  def change_balance(amount)
    self.balance += amount
    return nil if amount < 0 && self.balance <= 0
    self.save
  end

  def set_default_resolution
    self.resolution = 1
  end
end
