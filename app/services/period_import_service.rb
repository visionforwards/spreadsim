class PeriodImportService

  def initialize(instrument, csv_file)
    @instrument = instrument
    @csv_file = csv_file
  end

  def import
    periods = CSV.foreach(@csv_file).map do |row|
      row = row[0].split(';')
      Period.new(
        instrument_id: @instrument.id,
        quote_datetime: Time.zone.parse(row[0]),
        open_price: row[1],
        high_price: row[2],
        low_price: row[3],
        close_price: row[4],
        volume: row[5]
      )
    end
    Period.import(periods)
  end
end
