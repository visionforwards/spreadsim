class QuoteImportService

  def initialize(instrument, resolution, csv_file)
    @instrument = instrument
    @resolution = resolution
    @csv_file = csv_file
  end

  def import
    quotes = CSV.foreach(@csv_file).map do |row|
      Quote.new(get_attributes(row))
    end
    Quote.import(quotes)
  end

  def get_attributes(row)
    if row.count == 7
      {
        instrument_id: @instrument.id,
        datetime: DateTime.strptime("#{row[0]} #{row[1]}", "%m/%d/%Y %H:%M"),
        open: row[2],
        high: row[3],
        low: row[4],
        close: row[5],
        volume: row[6]
      }
    else
      {
        instrument_id: @instrument.id,
        datetime: DateTime.strptime("#{row[0]}", "%d/%m/%Y"),
        open: row[1],
        high: row[2],
        low: row[3],
        close: row[4],
        volume: row[5]
      }
    end
  end
end