# == Schema Information
#
# Table name: users
#
#  id                     :integer          not null, primary key
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  reset_password_token   :string
#  reset_password_sent_at :datetime
#  remember_created_at    :datetime
#  sign_in_count          :integer          default(0), not null
#  current_sign_in_at     :datetime
#  last_sign_in_at        :datetime
#  current_sign_in_ip     :inet
#  last_sign_in_ip        :inet
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  balance                :float            default(10000.0)
#

class User < ActiveRecord::Base
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable

  has_many :positions, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :trading_sessions

  def start_trading_session(instrument, balance, start_period_date)
    current_session = self.trading_sessions.where(instrument_id: instrument.id).first
    if current_session
      current_session.destroy
    end
    self.trading_sessions.create!(instrument_id: instrument.id,
                                  balance: balance,
                                  start_period_date: start_period_date)
  end

  def resume_trading_session(instrument)
    old_session = self.trading_sessions.where(instrument_id: instrument.id).first
    if old_session
      return old_session
    else
      nil
    end
  end
end
