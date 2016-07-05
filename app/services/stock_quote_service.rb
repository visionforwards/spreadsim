class StockQuoteService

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
end
