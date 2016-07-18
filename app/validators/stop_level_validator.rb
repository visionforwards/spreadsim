class StopLevelValidator < ActiveModel::Validator
  def validate(record)
    return true if record.stop_level.blank?

    if record.position_type == 'buy'
      if record.stop_level > record.period.close_price 
        record.errors[:base] << "Stop must be less then current close price"
      end
    end

    if record.position_type == 'sell'
      if record.stop_level < record.period.close_price 
        record.errors[:base] << "Stop must be less then current close price"
      end
    end
  end
end
