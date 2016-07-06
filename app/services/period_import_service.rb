class PeriodImportService < QuoteImportService

  def initialize(instrument, csv_file)
    @instrument = instrument
    @resolution = 1
    @csv_file = csv_file
    @csv_files = []
  end

  def import
    split_csv.each do |file|
      periods = CSV.foreach(file).map do |row|
        Period.new(get_attributes(row))
      end
      Period.import(periods, validate: false)
    end
  end

  def get_attributes(row)
    {
      instrument_id: @instrument.id,
      quote_date:     DateTime.strptime("#{row[0]} #{row[1]}", "%m/%d/%Y %H:%M"),
      quote_time:     DateTime.strptime("#{row[0]} #{row[1]}", "%m/%d/%Y %H:%M"),
      quote_datetime: DateTime.strptime("#{row[0]} #{row[1]}", "%m/%d/%Y %H:%M"),
      open_price:     row[2],
      high_price:     row[3],
      low_price:      row[4],
      close_price:    row[5],
      volume:         row[6]
    }
  end
end
