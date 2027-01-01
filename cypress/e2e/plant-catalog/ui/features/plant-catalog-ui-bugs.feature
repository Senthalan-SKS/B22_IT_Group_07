@m6 @ui @bug-report @225009X
Feature: M6 Bug report tests (UI) - reported by 225009X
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

  @BUG-015 @known-bug
  Scenario: BUG-015 A plant without stock shows a red Out of Stock badge
    When I open "/client/plants"
    Then "Rose Bush" has a red "Out of Stock" badge

  @BUG-015 @known-bug
  Scenario: BUG-015 The Buy button of a plant without stock is disabled
    When I open "/client/plants"
    Then the Buy button of "Rose Bush" is disabled
    And clicking Buy on "Rose Bush" does not leave the catalog

  @BUG-016 @known-bug
  Scenario: BUG-016 Buying 2 on the Buy Plant page reduces the stock from 10 to 8
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Buy Test Plant}/buy"
    And I enter the quantity "2"
    And I submit the "Buy Plant" form
    Then I see the success message "Purchase completed successfully."
    When I open "/client/plants/{plant:Buy Test Plant}/buy"
    Then the available stock on the Buy Plant page is "8"

  @BUG-017 @known-bug
  Scenario: BUG-017 The Total Price for 20 Peace Lily is 250.00
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I enter the quantity "20"
    Then the Total Price is "250.00"

  @BUG-018 @known-bug
  Scenario: BUG-018 Quantity 0 shows the message from the SRS
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I enter the quantity "0"
    And I submit the "Buy Plant" form
    Then the "Buy Plant" form shows "Quantity must be greater than 0" in red below "Quantity"
    And the client has 0 purchases
