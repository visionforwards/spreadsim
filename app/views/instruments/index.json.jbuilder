json.array!(@instruments) do |instrument|
  json.extract! instrument, :id, :name, :short_name, :description, :exchange
  json.url instrument_url(instrument, format: :json)
end
