json.array!(@positions) do |position|
  json.extract! position, :id, :user_id, :type, :amount, :period_id
  json.url position_url(position, format: :json)
end
