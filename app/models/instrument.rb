# == Schema Information
#
# Table name: instruments
#
#  id           :integer          not null, primary key
#  name         :string
#  short_name   :string
#  description  :string
#  exchange     :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  spread       :float
#  default_date :date
#

class Instrument < ActiveRecord::Base
  has_many :periods, dependent: :destroy
  has_many :quotes, dependent: :destroy
  has_many :trading_sessions

  validates_presence_of [:spread]

  def user_have_sessions?(user)
    if self.trading_sessions.where(user_id: user.id).empty?
      return false
    else
      return true
    end
  end
end
