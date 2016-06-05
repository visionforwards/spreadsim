class CreateOrders < ActiveRecord::Migration
  def change
    create_table :orders do |t|
      t.belongs_to :user, index: true, foreign_key: true
      t.belongs_to :position, index: true, foreign_key: true
      t.float :level, default: 0
      t.integer :amount, default: 0

      t.timestamps null: false
    end
  end
end
