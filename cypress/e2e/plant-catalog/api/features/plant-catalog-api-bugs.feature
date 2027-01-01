@m6 @api @bug-report @225009X
Feature: M6 Bug report tests (API) - reported by 225009X
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  Background:
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Foliage | Indoor  |
      | Shrubs  | Outdoor |
    And these plants exist:
      | name             | category | price | quantity |
      | Buy Test Plant   | Foliage  | 20.00 | 10       |
      | Concurrent Plant | Foliage  | 4.50  | 1        |
      | Peace Lily       | Foliage  | 12.50 | 20       |
      | Rose Bush        | Shrubs   | 8.00  | 0        |

  @BUG-016 @known-bug
  Scenario: BUG-016 Buying 1 through the API reduces the stock from 10 to 9
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Buy Test Plant}, "quantity": 1 }
      """
    Then the response is 201 with the message "Purchase completed successfully."
    When I send GET "/api/client/plants/{plant:Buy Test Plant}/buy-info" as client
    Then the response data includes:
      """
      { "availableStock": 9 }
      """

  @BUG-016 @known-bug
  Scenario: BUG-016 Two purchases at the same moment cannot both get the last plant
    When I send POST "/api/client/purchases" as client 2 times at the same moment with body:
      """
      { "plantId": {plant:Concurrent Plant}, "quantity": 1 }
      """
    Then one request returns 201 and the other returns 409
    And the stock of "Concurrent Plant" is 0
