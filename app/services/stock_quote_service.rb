class StockQuoteService

  RESOLUTIONS = ["1","5","15","30","60","240","D"]
  INTRADAY = ["1","5","15","30","60","240"]

  def initialize(quotes)
    @quotes = quotes
  end

  def to_udf
    result = {
      t: @quotes.map(&:datetime).map(&:to_i),
      c: @quotes.map(&:close),
      o: @quotes.map(&:open),
      h: @quotes.map(&:high),
      l: @quotes.map(&:low),
      v: @quotes.map(&:volume),
      s: "ok"
    }
    result[:s] = 'no_data' unless result[:t].any?
    result
  end

  def to_filter_params
    @quotes.map { |quote|
      {
        datetime: quote.datetime,
        open: quote.open,
        close: quote.close,
        high: quote.high,
        low: quote.low,
        volume: quote.volume
      }
    }
  end

  def self.get_data_all_resolution(instrument_id, from, to)
    resolutions = Hash.new
    RESOLUTIONS.each do |resolution|
      quotes = Quote.where(instrument_id: instrument_id).where(resolution: resolution).between(from, to).order('datetime')
      resolutions[resolution] = quotes.map { |quote|
        {
          datetime: quote.datetime,
          open: quote.open,
          close: quote.close,
          high: quote.high,
          low: quote.low,
          volume: quote.volume
        }
      }
    end
    resolutions
  end
end
