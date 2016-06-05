class AddClosedToPositions < ActiveRecord::Migration
  def change
    add_column :positions, :closed, :boolean, default: false
  end
end
