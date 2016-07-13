class AddResolutionToTradingSessions < ActiveRecord::Migration
  def change
    add_column :trading_sessions, :resolution, :string
  end
end
