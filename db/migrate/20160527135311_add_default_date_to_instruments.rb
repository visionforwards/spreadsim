class AddDefaultDateToInstruments < ActiveRecord::Migration
  def change
    add_column :instruments, :default_date, :date
  end
end
