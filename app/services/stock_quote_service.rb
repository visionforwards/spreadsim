class StockQuoteService

  def initialize(quotes)
    @quotes = quotes
  end

  def to_udf
    result = {
      t: @quotes.map(&:quote_datetime).map(&:to_i),
      c: @quotes.map(&:close_price),
      o: @quotes.map(&:open_price),
      h: @quotes.map(&:high_price),
      l: @quotes.map(&:low_price),
      v: @quotes.map(&:volume),
      s: "ok"
    }
    result[:s] = 'no_data' unless result[:t].any?
    result
  end

  def resolutions(resolution)
    case resolution
    when "1"
      group_quotes_by_resolution_1
    when "5"
      group_quotes_by_resolution_5
    when "15"
      group_quotes_by_resolution_15
    end
    self
  end

  def group_quotes_by_resolution_1
  end

  def group_quotes_by_resolution_5
  end

  def group_quotes_by_resolution_15
  end
end
