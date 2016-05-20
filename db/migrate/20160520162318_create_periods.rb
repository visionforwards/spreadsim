class CreatePeriods < ActiveRecord::Migration
  def change
    create_table :periods do |t|
      t.belongs_to :instrument, index: true, foreign_key: true
      t.date :quote_date
      t.time :quote_time
      t.float :open_price
      t.float :close_price
      t.float :low_price
      t.float :high_price
      t.float :volume

      t.timestamps null: false
    end

    add_index :periods, :quote_date
  end
end
