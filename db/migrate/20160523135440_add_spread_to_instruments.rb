class AddSpreadToInstruments < ActiveRecord::Migration
  def change
    add_column :instruments, :spread, :float
  end
end
