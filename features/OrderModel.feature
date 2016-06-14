Feature: Order Model

  Scenario: Checking order type buy - stop
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'buy' with level of '2.0' and amount of '1'
    Then Order type is 'stop'

  Scenario: Checking order type buy - limit
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'buy' with level of '0.9' and amount of '1'
    Then Order type is 'limit'

  Scenario: Checking order type sell - limit
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'sell' with level of '2.0' and amount of '1'
    Then Order type is 'limit'

  Scenario: Checking order type sell - stop
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'sell' with level of '0.9' and amount of '1'
    Then Order type is 'stop'

  Scenario: Predicting Order Buy Stop
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'buy' with level of '2.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Predicting Order Buy Limit
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '10.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'buy' with level of '9.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Predicting Order Sell Limit
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'sell' with level of '2.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Predicting Order Sell Stop
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '10.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'sell' with level of '9.0' and amount of '1'
    Then Order should be predicted to trigger in the second period