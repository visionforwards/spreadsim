class AddOrderDirectionToOrders < ActiveRecord::Migration
  def change
    add_column :orders, :order_direction, :integer, default: 0
  end
end
