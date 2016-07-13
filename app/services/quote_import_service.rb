class QuoteImportService

  def initialize(instrument, resolution, csv_file)
    @instrument = instrument
    @resolution = resolution
    @csv_file = csv_file
    @csv_files = []
  end

  def import
    ActiveRecord::Base.logger.level = 1
    split_csv.each do |file|
      quotes = CSV.foreach(file).map do |row|
        Quote.new(get_attributes(row))
      end
      Rails.logger.info("Quote: #{quotes.last.datetime} #{file.path}")
      Quote.import(quotes)
    end
    ActiveRecord::Base.logger.level = 0
  end

  def get_attributes(row)
    if row.count == 7
      {
        instrument_id: @instrument.id,
        resolution: @resolution,
        datetime: DateTime.strptime("#{row[0]} #{row[1]}", "%m/%d/%Y %H:%M"),
        open:   row[2],
        high:   row[3],
        low:    row[4],
        close:  row[5],
        volume: row[6]
      }
    else
      {
        instrument_id: @instrument.id,
        resolution: @resolution,
        datetime: DateTime.strptime("#{row[0]}", "%m/%d/%Y"),
        open:   row[1],
        high:   row[2],
        low:    row[3],
        close:  row[4],
        volume: row[5]
      }
    end
  end

  def split_csv
    lines = `cat "#{@csv_file}" | wc -l`.to_i
    if lines > 1_500_000
      file_count = 1000
    elsif lines > 1_000_000
      file_count = 500
    elsif lines > 500_000
      file_count = 100
    elsif lines > 100_000
      file_count = 50
    elsif lines > 50_000
      file_count = 10
    else
      file_count = 1
    end
    lines_per_file = (lines / file_count)+10

    start = 0
    file_count.times do |i|
      finish = start + lines_per_file
      
      file = Tempfile.new("#{@instrument.name}_#{@resolution}_#{i}_", Rails.root.join('tmp'))
      `tail -n #{lines - start} "#{@csv_file}" | head -n #{lines_per_file} >> #{file.path}`

      start = finish
      @csv_files << file
    end

    @csv_files
  end
end