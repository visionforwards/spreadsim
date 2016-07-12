class CreateTradingSessions < ActiveRecord::Migration
  def change
    create_table :trading_sessions do |t|
      t.belongs_to :user, index: true, foreign_key: true
      t.belongs_to :instrument, index: true, foreign_key: true
      t.float :start_balance
      t.float :balance
      t.datetime :start_period_date
      t.datetime :last_period_date

      t.timestamps null: false
    end
  end
end
