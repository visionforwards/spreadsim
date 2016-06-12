class AddQuoteDateTimeToPeriods < ActiveRecord::Migration
  def change
    add_column :periods, :quote_datetime, :datetime, index:true
  end
end
