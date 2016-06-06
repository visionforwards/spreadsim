module OrdersHelper
  def buy_sell_order_label_class(order_input)
    case order_input.order_direction
      when 'buy'
        'label-success'
      when 'sell'
        'label-danger'
      else
        ''
    end
  end

  def buy_sell_order_label(order_input)
    case order_input.order_direction
      when 'sell'
        'S'
      when 'buy'
        'L'
      else
        ''
    end
  end
end
