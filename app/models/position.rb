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
#  closed                    :boolean          default("false")
#  order_id                  :integer
#  stop_level                :float
#  limit_level               :float
#  stop_trigger_position_id  :integer
#  limit_trigger_position_id :integer
#

class Position < ActiveRecord::Base
  belongs_to :user
  belongs_to :period
  belongs_to :order

  validates :amount, numericality: {greater_than: 0, less_than: 101}
  validates_presence_of :position_type
  validates_presence_of :user_id
  validates_presence_of :period_id

  enum position_type: [:buy, :sell]

  scope :closed_status, -> { where("closed = true") }
  scope :open_status, -> { where("closed = false") }

  before_save :predict_stop_limit_trigger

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

  def g_l(period)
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
        period = Period
                     .where("close_price < #{self.stop_level} AND quote_datetime > '#{self.period.quote_datetime}'")
                     .order(quote_datetime: "ASC").first
        self.stop_trigger_position_id = period.id
        self.save
      else
        period = Period
                     .where("close_price > #{self.stop_level} AND quote_datetime > '#{self.period.quote_datetime}'")
                     .order(quote_datetime: "ASC").first
        self.stop_trigger_position_id = period.id
        self.save
      end
    end

    if self.limit_level
      if self.position_type == 'buy'
        period = Period
                     .where("close_price > #{self.limit_level} AND quote_datetime > '#{self.period.quote_datetime}'")
                     .order(quote_datetime: "ASC").first
        self.limit_trigger_position_id = period.id
        self.save
      else
        period = Period
                     .where("close_price < #{self.limit_level} AND quote_datetime > '#{self.period.quote_datetime}'")
                     .order(quote_datetime: "ASC").first
        self.limit_trigger_position_id = period.id
        self.save
      end
    end
  end

  def self.predict_all
    raise 'To implement'
    #Only if limit_level or stop_level is set and trigger ids are nil respectively
  end
end
