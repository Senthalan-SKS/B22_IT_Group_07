@m2 @api @bug-report @225027B
Feature: M2 Bug report tests (API) - reported by 225027B
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  @BUG-011 @known-bug
  Scenario: BUG-011 The purchases API returns only the purchases of the token owner
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name            | category | price  | quantity |
      | Boston Fern     | Ferns    | 200.00 | 20       |
      | Maidenhair Fern | Ferns    | 100.00 | 30       |
    And these sales exist:
      | plant           | quantity | customer |
      | Boston Fern     | 1        | user     |
      | Maidenhair Fern | 1        | user     |
    And client "user2" is registered with password "User2@123"
    And the purchase of "Maidenhair Fern" belongs to client "user2"
    When I send GET "/api/client/purchases" as client
    Then the response status is 200
    And the listed "plantName" values are "Boston Fern"
