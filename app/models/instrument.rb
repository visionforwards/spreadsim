# == Schema Information
#
# Table name: instruments
#
#  id          :integer          not null, primary key
#  name        :string
#  short_name  :string
#  description :string
#  exchange    :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#

class Instrument < ActiveRecord::Base
  has_many :periods, dependent: :destroy
end
