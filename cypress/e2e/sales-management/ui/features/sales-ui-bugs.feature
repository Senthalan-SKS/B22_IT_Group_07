@m4 @ui @bug-report @225046G
Feature: M4 Bug report tests (UI) - reported by 225046G
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  @BUG-001 @known-bug
  Scenario: BUG-001 The Sell Plant page shows the stock left after a Client purchase
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Fruits | Indoor |
    And these plants exist:
      | name   | category | price | quantity |
      | Papaya | Fruits   | 20.00 | 20       |
    And I am logged in to the Client App as "user"
    And I am logged in to the Admin App
    When I open "/admin/sales/new"
    Then the "Plant" list in the "Sell Plant" form offers only "Papaya (Stock: 20)"
    When I open "/client/plants"
    And I click Buy on "Papaya"
    And I enter the quantity "5"
    And I submit the "Buy Plant" form
    Then I see the success message "Purchase completed successfully."
    And "Papaya" in the "My Purchases" list has:
      | Quantity | 5 |
    When I open "/admin/sales/new"
    Then the "Plant" list in the "Sell Plant" form offers only "Papaya (Stock: 15)"
