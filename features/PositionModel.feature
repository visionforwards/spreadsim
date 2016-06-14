Feature: Position Model

  Scenario: Predicting Buy Position Stop
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.1' at '01/01/2016' '2:00'
    When I create an position with direction of 'buy' with stop of '0.25' and amount of '1'
    Then Position stop should be predicted in the second period

  Scenario: Predicting Sell Position Stop
    Given there is an instrument with spread of '0.5'
    * there is an initial period with close price of '1.0' at '01/01/2016' '0:00'
    * there is a period with close price of '0.3' at '01/01/2016' '2:00'
    When I create an position with direction of 'sell' with stop of '0.25' and amount of '1'
    Then Position stop should be predicted in the second period