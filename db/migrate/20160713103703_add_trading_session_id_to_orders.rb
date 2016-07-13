class AddTradingSessionIdToOrders < ActiveRecord::Migration
  def change
    add_column :orders, :trading_session_id, :integer
  end
end
