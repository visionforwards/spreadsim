class AddBalanceToUsers < ActiveRecord::Migration
  def change
    add_column :users, :balance, :float, default: 10000.0
  end
end
