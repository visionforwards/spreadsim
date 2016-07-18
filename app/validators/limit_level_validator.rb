class LimitLevelValidator < ActiveModel::Validator
  def validate(record)
    return true if record.limit_level.blank?

    if record.position_type == 'buy'
      if record.limit_level < record.period.close_price 
        record.errors[:base] << "Limit must be more then current close price"
      end
    end

    if record.position_type == 'sell'
      if record.limit_level > record.period.close_price 
        record.errors[:base] << "Limit must be less then current close price"
      end
    end
  end
end
