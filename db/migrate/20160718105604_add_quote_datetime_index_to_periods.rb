class AddQuoteDatetimeIndexToPeriods < ActiveRecord::Migration
  def change
    add_index(:periods, :quote_datetime)
  end
end
