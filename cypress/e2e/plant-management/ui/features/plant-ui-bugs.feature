@m3 @ui @bug-report @225104J
Feature: M3 Bug report tests (UI) - reported by 225104J
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  Background:
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |

  @BUG-003 @known-bug
  Scenario: BUG-003 A plant cannot be added with price 0 on the Add Plant page
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Zero Price Plant |
      | Category | Ferns            |
      | Price    | 0                |
      | Quantity | 5                |
    And I submit the "Plant" form
    Then the "Plant" form shows "Price must be greater than 0" in red below "Price"

  @BUG-004 @known-bug
  Scenario: BUG-004 Page 2 of 14 plants shows records 11 to 14
    Given 14 plants named "Plant" exist in "Ferns"
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I go to page 2 of the "Plants" list
    Then the "Plants" list shows only "Plant 11, Plant 12, Plant 13, Plant 14" in "Name"

  @BUG-004 @known-bug
  Scenario: BUG-004 Page 2 of a search with 11 matches shows the last match
    Given 11 plants named "Page Item" exist in "Ferns"
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I search the "Plants" list for "Page Item"
    And I go to page 2 of the "Plants" list
    Then the "Plants" list shows only "Page Item 11" in "Name"

  @BUG-005 @known-bug
  Scenario: BUG-005 A plant with quantity 5 has no Low badge
    Given these plants exist:
      | name     | category | price | quantity |
      | Qty Zero | Ferns    | 10.00 | 0        |
      | Qty Four | Ferns    | 10.00 | 4        |
      | Qty Five | Ferns    | 10.00 | 5        |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    Then the Low badge is shown for "Qty Zero"
    And the Low badge is shown for "Qty Four"
    And no Low badge is shown for "Qty Five"

  @BUG-006 @known-bug
  Scenario: BUG-006 The Buy page and the Admin list show the reduced stock
    Given these plants exist:
      | name       | category | price | quantity |
      | Stock Fern | Ferns    | 10.00 | 10       |
    And I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Stock Fern}/buy"
    And I enter the quantity "2"
    And I submit the "Buy Plant" form
    And I see the success message "Purchase completed successfully."
    And I open "/client/plants/{plant:Stock Fern}/buy"
    Then the available stock on the Buy Plant page is "8"
    Given I am logged in to the Admin App
    When I open "/admin/plants"
    Then "Stock Fern" in the "Plants" list has:
      | Quantity | 8 |

  @BUG-007
  Scenario: BUG-007 Sub-categories with the same name can be told apart in the Category list
    Given these categories exist:
      | name  | parent  |
      | Ferns | Outdoor |
    And I am logged in to the Admin App
    When I open "/admin/plants/add"
    Then every "Category" option in the "Plant" form identifies its parent:
      | Indoor > Ferns  |
      | Outdoor > Ferns |
