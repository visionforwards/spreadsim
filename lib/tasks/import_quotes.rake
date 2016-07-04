namespace :import do
  task quotes: :environment do
    instrument = Instrument.find_by_name(ENV['instrument'])
    QuoteImportService.new(instrument, ENV['resolution'], ENV['csv_file']).import
  end
end
