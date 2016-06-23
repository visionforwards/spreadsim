@positions
Feature: Position Model

  Scenario: Predicting Buy Position Stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.1' at '01/01/2016' '2:00'
    When I create a position with direction of 'buy' with stop of '0.25' and amount of '1'
    Then Position stop should be predicted in the second period

  Scenario: Predicting Sell Position Stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.3' at '01/01/2016' '2:00'
    When I create a position with direction of 'sell' with stop of '0.25' and amount of '1'
    Then Position stop should be predicted in the second period

  Scenario: Predicting Buy Position Limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.3' at '01/01/2016' '2:00'
    When I create a position with direction of 'buy' with limit of '0.25' and amount of '1'
    Then Position limit should be predicted in the second period

  Scenario: Predicting Sell Position Limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.1' at '01/01/2016' '2:00'
    When I create a position with direction of 'sell' with limit of '0.25' and amount of '1'
    Then Position limit should be predicted in the second period

  Scenario: Closing position manualy
    Given there is an instrument with spread of '1'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '0.1' at '01/01/2016' '0:00'
    * I create a position with direction of 'buy' and with amount of '1'
    * there is a period with close price of '1.0' at '01/01/2016' '2:00'
    When I close position in the second period
    Then Position is closed
    * user balance is '14000.0'

  Scenario: Closing Buy Position Stop
    Given there is an instrument with spread of '1'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.1' at '01/01/2016' '2:00'
    * I create a position with direction of 'buy' with stop of '0.25' and amount of '1' for current user
    *  Position stop should be predicted in the second period
    When I check positions in the second period
    Then Position is closed
    * user balance is '-4000.0'

  Scenario: Closing Sell Position Stop
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.3' at '01/01/2016' '2:00'
    * I create a position with direction of 'sell' with stop of '0.25' and amount of '1'
    * Position stop should be predicted in the second period
    When I check positions in the second period
    Then Position is closed
    * user balance is '14500.0'

  Scenario: Closing Buy Position Limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.3' at '01/01/2016' '2:00'
    * I create a position with direction of 'buy' with limit of '0.25' and amount of '1'
    * Position limit should be predicted in the second period
    When I check positions in the second period
    Then Position is closed
    * user balance is '500.0'

  Scenario: Closing Sell Position Limit
    Given there is an instrument with spread of '0.5'
    * there is a user with balance of '10000'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.1' at '01/01/2016' '2:00'
    * I create a position with direction of 'sell' with limit of '0.25' and amount of '1'
    * Position limit should be predicted in the second period
    When I check positions in the second period
    Then Position is closed
    * user balance is '16500.0'