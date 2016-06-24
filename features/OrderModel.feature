@orders
Feature: Order Model

  Scenario: Checking Order type buy - stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'buy' with level of '2.0' and amount of '1'
    Then Order type is 'stop'

  Scenario: Checking Order type buy - limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'buy' with level of '0.9' and amount of '1'
    Then Order type is 'limit'

  Scenario: Checking Order type sell - limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'sell' with level of '2.0' and amount of '1'
    Then Order type is 'limit'

  Scenario: Checking Order type sell - stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    When I create an order with direction of 'sell' with level of '0.9' and amount of '1'
    Then Order type is 'stop'

  Scenario: Predicting Order Buy Stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'buy' with level of '2.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Predicting Order Buy Limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '10.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'buy' with level of '9.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Predicting Order Sell Limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'sell' with level of '2.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Predicting Order Sell Stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '10.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    When I create an order with direction of 'sell' with level of '9.0' and amount of '1'
    Then Order should be predicted to trigger in the second period

  Scenario: Checking Order type buy triggered
    Given there is an instrument with spread of '0.1'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '2.0' at '01/01/2016' '2:00'
    * there is an order with direction of 'buy' and level of '1.2' and amount of '1' for current user
    When I check orders in the second period
    Then Order is closed
    * new position from order is opened
    * new position type is 'buy'
    * new position is linked to the order
    * new position amount is '1'

  Scenario: Checking Order type sell triggered
    Given there is an instrument with spread of '0.1'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '5.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    * there is an order with direction of 'sell' and level of '4.0' and amount of '1' for current user
    When I check orders in the second period
    Then Order is closed
    * new position from order is opened
    * new position type is 'sell'
    * new position is linked to the order
    * new position amount is '1'

  Scenario: Checking Order type buy - stop triggered
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    * there is an order with direction of 'buy' with level of '2.0' and amount of '2' and stop level of '1.5' for current user
    When I check orders in the second period
    Then Order is closed
    * new position from order is opened
    * new position type is 'buy'
    * new position is linked to the order
    * new position amount is '2'
    * new position stop level is '1.5'

  Scenario: Checking Order type sell - stop triggered
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    * there is an order with direction of 'sell' with level of '2.0' and amount of '2' and stop level of '1.5' for current user
    When I check orders in the second period
    Then Order is closed
    * new position from order is opened
    * new position type is 'sell'
    * new position is linked to the order
    * new position amount is '2'
    * new position stop level is '1.5'

  Scenario: Checking Order type buy - limit triggered
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    * there is an order with direction of 'buy' with level of '2.0' and amount of '2' and limit level of '1.5' for current user
    When I check orders in the second period
    Then Order is closed
    * new position from order is opened
    * new position type is 'buy'
    * new position is linked to the order
    * new position amount is '2'
    * new position limit level is '1.5'

  Scenario: Checking Order type sell - limit triggered
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '3.0' at '01/01/2016' '2:00'
    * there is an order with direction of 'sell' with level of '2.0' and amount of '2' and limit level of '1.5' for current user
    When I check orders in the second period
    Then Order is closed
    * new position from order is opened
    * new position type is 'sell'
    * new position is linked to the order
    * new position amount is '2'
    * new position limit level is '1.5'