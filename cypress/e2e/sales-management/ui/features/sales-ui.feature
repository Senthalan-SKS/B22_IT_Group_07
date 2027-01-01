@m4 @ui @225046G
Feature: M4 Sales management - UI
  Sales list, search, filters, sorting, selling and deleting (SRS 6.5)

  Background:
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Cactus | Indoor |
    And these plants exist:
      | name          | category | price | quantity |
      | Prickly Pears | Cactus   | 10.50 | 5        |
    And I am logged in to the Admin App

  @UI_M04_001
  Scenario: UI_M04_001 The newest sale is listed first
    Given these sales exist:
      | plant         | quantity | customer | sold on          |
      | Prickly Pears | 1        | Admin    | 2026-11-25 08:00 |
      | Prickly Pears | 2        | Admin    | 2026-11-20 08:00 |
    When I open "/admin/sales"
    Then the "Sales" list shows only "1, 2" in "Quantity"

  @UI_M04_002
  Scenario: UI_M04_002 A sale made in the Admin App shows Admin as customer
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
    When I open "/admin/sales"
    Then "Prickly Pears" in the "Sales" list has:
      | Customer | Admin |

  @UI_M04_003
  Scenario: UI_M04_003 Searching for admin finds the Admin sales
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
      | Prickly Pears | 2        | user     |
    When I open "/admin/sales"
    And I search the "Sales" list for "admin"
    Then the "Sales" list shows only "Admin" in "Customer"

  @UI_M04_004
  Scenario: UI_M04_004 The customer type filter shows only Client purchases
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
      | Prickly Pears | 2        | user     |
    When I open "/admin/sales"
    And I filter the "Sales" list by "Customer type" = "Client"
    Then the "Sales" list shows only "user" in "Customer"

  @UI_M04_005 @needs-review
  Scenario: UI_M04_005 A From date after the To date is refused
    # Needs review: the page says: "Sold to" must be on or after "Sold from". SRS v2.1 gives the text below.
    When I open "/admin/sales"
    And I filter the sales from "2026-11-25" to "2026-11-20"
    Then the date filter shows the error "\"Sold to\" must be on or after \"Sold from\""

  @UI_M04_006
  Scenario: UI_M04_006 Sales can be sorted by Total price ascending
    Given these plants exist:
      | name   | category | price | quantity |
      | Papaya | Cactus   | 4.00  | 20       |
    And these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
      | Papaya        | 1        | Admin    |
      | Papaya        | 3        | Admin    |
    When I open "/admin/sales"
    And I sort the "Sales" list by "Total price" ascending
    Then the "Sales" list shows only "4.00, 12.00, 21.00" in "Total price"

  @UI_M04_007
  Scenario: UI_M04_007 A search with no match says so
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
    When I open "/admin/sales"
    And I search the "Sales" list for "zzzzzz"
    Then the "Sales" list says "No sales found"

  @UI_M04_008
  Scenario: UI_M04_008 The Plant list shows the name and stock
    When I open "/admin/sales/new"
    Then the "Plant" list in the "Sell Plant" form offers only "Prickly Pears (Stock: 5)"

  @UI_M04_009
  Scenario: UI_M04_009 A plant without stock is not offered
    Given these plants exist:
      | name      | category | price | quantity |
      | Out Plant | Cactus   | 5.00  | 0        |
    When I open "/admin/sales/new"
    Then the "Plant" list in the "Sell Plant" form does not offer "Out Plant"

  @UI_M04_010
  Scenario: UI_M04_010 A plant can be sold
    When I open "/admin/sales/new"
    And I fill in the "Sell Plant" form:
      | Plant    | Prickly Pears |
      | Quantity | 2 |
    And I submit the "Sell Plant" form
    Then I am on the page "/admin/sales"
    And I see the success message "Sale completed successfully"

  @UI_M04_011
  Scenario: UI_M04_011 A sale without a plant is refused
    When I open "/admin/sales/new"
    And I fill in the "Sell Plant" form:
      | Plant    | (empty) |
      | Quantity | 1 |
    And I submit the "Sell Plant" form
    Then the "Sell Plant" form shows "Plant is required" in red below "Plant"

  @UI_M04_012
  Scenario: UI_M04_012 A sale without a quantity is refused
    When I open "/admin/sales/new"
    And I fill in the "Sell Plant" form:
      | Plant    | Prickly Pears |
      | Quantity | (empty) |
    And I submit the "Sell Plant" form
    Then the "Sell Plant" form shows "Quantity is required" in red below "Quantity"

  @UI_M04_013
  Scenario: UI_M04_013 A quantity of 0 is refused
    When I open "/admin/sales/new"
    And I fill in the "Sell Plant" form:
      | Plant    | Prickly Pears |
      | Quantity | 0 |
    And I submit the "Sell Plant" form
    Then the "Sell Plant" form shows "Quantity must be greater than 0" in red below "Quantity"

  @UI_M04_014
  Scenario: UI_M04_014 A quantity above the stock is refused
    When I open "/admin/sales/new"
    And I fill in the "Sell Plant" form:
      | Plant    | Prickly Pears |
      | Quantity | 6 |
    And I submit the "Sell Plant" form
    Then the "Sell Plant" form shows "Only 5 items available in stock" in red below "Quantity"

  @UI_M04_015
  Scenario: UI_M04_015 A sale can be deleted
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
    When I open "/admin/sales"
    And I click "Delete" for "Prickly Pears" in the "Sales" list
    And I confirm the prompt
    Then I see the success message "Sale deleted successfully"
