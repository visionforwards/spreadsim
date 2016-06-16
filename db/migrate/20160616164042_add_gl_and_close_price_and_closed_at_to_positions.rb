class AddGlAndClosePriceAndClosedAtToPositions < ActiveRecord::Migration
  def change
    add_column :positions, :gl, :float
    add_column :positions, :close_price, :float
    add_column :positions, :closed_at, :datetime
  end
end
