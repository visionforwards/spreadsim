class AddIndexQuotesInstrumentIdQuoteDatetime < ActiveRecord::Migration
  def change
    add_index(:quotes, [:instrument_id, :resolution, :datetime])
  end
end
