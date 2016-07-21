class OrderLimitLevelValidator < ActiveModel::Validator
  def validate(record)
    return true if record.limit_level.blank?

    if record.order_direction == 'buy'
      if record.limit_level < record.period.close_price 
        record.errors[:base] << "Limit must be more then level"
      end
    end

    if record.order_direction == 'sell'
      if record.limit_level > record.period.close_price 
        record.errors[:base] << "Limit must be less then level"
      end
    end
  end
end
