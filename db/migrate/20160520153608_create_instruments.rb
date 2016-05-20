class CreateInstruments < ActiveRecord::Migration
  def change
    create_table :instruments do |t|
      t.string :name
      t.string :short_name
      t.string :description
      t.string :exchange

      t.timestamps null: false
    end
    add_index :instruments, :name
    add_index :instruments, :exchange
  end
end
