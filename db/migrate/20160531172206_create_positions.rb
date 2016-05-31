class CreatePositions < ActiveRecord::Migration
  def change
    create_table :positions do |t|
      t.belongs_to :user, index: true, foreign_key: true
      t.integer :type
      t.integer :amount
      t.belongs_to :period, index: true, foreign_key: true

      t.timestamps null: false
    end
  end
end
