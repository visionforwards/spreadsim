namespace :import do
  task quotes: :environment do
    tmp_file = Tempfile.new('quotes')
    tmp_file.write(RestClient.get(ENV['csv_file']))
    tmp_file.rewind

    instrument = Instrument.find_by_name(ENV['instrument'])
    QuoteImportService.new(instrument, ENV['resolution'], tmp_file.path).import
  end

  task periods: :environment do
    tmp_file = Tempfile.new('periods')
    tmp_file.write(RestClient.get(ENV['csv_file']))
    tmp_file.rewind

    instrument = Instrument.find_by_name(ENV['instrument'])
    PeriodImportService.new(instrument, tmp_file.path).import
  end

  task markets: :environment do
    QuoteSyncService.new.check_number_of_lines_and_import
  end

  task synchronize_instruments: :environment do
    SynchronizeInstrumentsService.new.synchronize
  end
end
