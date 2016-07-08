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
