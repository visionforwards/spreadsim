class AddStateToTradingSessions < ActiveRecord::Migration
  def change
    add_column :trading_sessions, :state, :text
  end
end
