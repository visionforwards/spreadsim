class CreateQuotes < ActiveRecord::Migration
  def change
    create_table :quotes do |t|
      t.references :instrument, index: true, foreign_key: true
      t.string :resolution
      t.datetime :datetime
      t.float :open
      t.float :close
      t.float :low
      t.float :high
      t.float :volume

      t.timestamps null: false
    end
  end
end
