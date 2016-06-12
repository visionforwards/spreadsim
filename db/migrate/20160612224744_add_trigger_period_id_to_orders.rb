class AddTriggerPeriodIdToOrders < ActiveRecord::Migration
  def change
    add_column :orders, :trigger_period_id, :integer
  end
end
