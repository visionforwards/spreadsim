class AddIndexPeriodsInstrumentIdQuoteDatetime < ActiveRecord::Migration
  def change
    add_index(:periods, [:instrument_id, :quote_datetime])
  end
end
