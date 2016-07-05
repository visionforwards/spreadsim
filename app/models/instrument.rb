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

  validates_presence_of [:spread]
end
