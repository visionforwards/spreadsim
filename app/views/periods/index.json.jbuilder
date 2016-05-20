json.array!(@periods) do |period|
  json.extract! period, :id, :instrument_id, :quote_date, :quote_time, :open_price, :close_price, :low_price, :high_price, :volume
  json.url period_url(period, format: :json)
end
