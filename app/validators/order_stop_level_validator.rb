class OrderStopLevelValidator < ActiveModel::Validator
  def validate(record)
    return true if record.stop_level.blank?

    if record.order_direction == 'buy'
      if record.stop_level > record.period.close_price 
        record.errors[:base] << "Stop must be less then level"
      end
    end

    if record.order_direction == 'sell'
      if record.stop_level < record.period.close_price 
        record.errors[:base] << "Stop must be less then level"
      end
    end
  end
end
