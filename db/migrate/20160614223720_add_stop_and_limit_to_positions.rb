class AddStopAndLimitToPositions < ActiveRecord::Migration
  def change
    add_column :positions, :stop_level, :float
    add_column :positions, :limit_level, :float
    add_column :positions, :stop_trigger_position_id, :int
    add_column :positions, :limit_trigger_position_id, :int
  end
end
