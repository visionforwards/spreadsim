class AddStopLimitToOrders < ActiveRecord::Migration
  def change
    add_column :orders, :stop_level, :float
    add_column :orders, :limit_level, :float
  end
end
