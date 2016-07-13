# == Schema Information
#
# Table name: quotes
#
#  id            :integer          not null, primary key
#  instrument_id :integer
#  resolution    :string
#  datetime      :datetime
#  open          :float
#  close         :float
#  low           :float
#  high          :float
#  volume        :float
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#

class Quote < ActiveRecord::Base
  belongs_to :instrument

  validates_presence_of :instrument_id, :resolution, :datetime, :open, :close, :low, :high, :volume

  scope :between, ->(from, to) {
    where(datetime: from..to)
  }

  scope :by_instrument_name_resolution, ->(symbol, resolution) {
    joins(:instrument).where('instruments.name': symbol).where(resolution: resolution)
  }
end
