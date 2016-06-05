class Order < ActiveRecord::Base
  belongs_to :position
  belongs_to :user

  validates :amount, numericality: { greater_than: 0, less_than: 101 }
  validates_presence_of :level
  validates_presence_of :position_id
  validates_presence_of :user_id

end
