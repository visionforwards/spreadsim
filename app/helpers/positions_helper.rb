module PositionsHelper
  def buy_sell_label_class(position)
    case position.position_type
      when 'buy'
        'label-success'
      when 'sell'
        'label-danger'
      else
        ''
    end
  end

  def buy_sell_position_label(position)
    case position.position_type
      when 'sell'
        'S'
      when 'buy'
        'L'
      else
        ''
    end
  end
end
