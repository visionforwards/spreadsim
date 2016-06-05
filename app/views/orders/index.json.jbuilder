json.array!(@orders) do |order|
  json.extract! order, :id, :user, :position_id, :level, :amount
  json.url order_url(order, format: :json)
end
