# == Schema Information
#
# Table name: positions
#
#  id            :integer          not null, primary key
#  user_id       :integer
#  position_type :integer
#  amount        :integer
#  period_id     :integer
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#

class Position < ActiveRecord::Base
  belongs_to :user
  belongs_to :period

  validates :amount, numericality: { greater_than: 0, less_than: 100 }
  validates_presence_of :position_type

  enum position_type: [ :buy, :sell ]

  def purchase_price
    if self.position_type == "buy"
      self.period.buy
    else
      self.period.sell
    end
  end

  def g_l(period)
    (period.close_price_of_the_day - self.purchase_price) * self.amount * 10000
  end
end
