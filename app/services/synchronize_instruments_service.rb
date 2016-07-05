class SynchronizeInstrumentsService

  def initialize
    @instruments = Instrument.all
  end

  def synchronize
    @instruments.each do |instrument|
      instrument.quotes.where(resolution: '1').find_in_batches do |group|
        puts group.last
        group.each do |quote|
          period = Period.where(instrument_id: instrument.id).where(quote_datetime: quote.datetime).first_or_create do |period|
            period.instrument_id = instrument.id
            period.quote_date     = quote.datetime
            period.quote_time     = quote.datetime
            period.open_price     = quote.open
            period.close_price    = quote.close
            period.low_price      = quote.low
            period.high_price     = quote.high
            period.volume         = quote.volume
            period.quote_datetime = quote.datetime
          end
          period.save
        end
      end
    end
  end
end