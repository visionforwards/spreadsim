class AddIndexPeriodsInstrumentIdQuoteDateQuoteTime < ActiveRecord::Migration
  def change
    add_index(:periods, [:instrument_id, :quote_date, :quote_time])
  end
end
