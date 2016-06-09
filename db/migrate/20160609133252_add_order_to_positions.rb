class AddOrderToPositions < ActiveRecord::Migration
  def change
    add_reference :positions, :order, index: true, foreign_key: true
  end
end
