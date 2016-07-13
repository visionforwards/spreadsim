class AddTradingSessionIdToPositions < ActiveRecord::Migration
  def change
    add_column :positions, :trading_session_id, :integer
  end
end
