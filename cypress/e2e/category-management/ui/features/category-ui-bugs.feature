@m2 @ui @bug-report @225027B
Feature: M2 Bug report tests (UI) - reported by 225027B
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  @BUG-010 @known-bug
  Scenario: BUG-010 Reset clears the search box on the Categories page
    Given these categories exist:
      | name    | parent |
      | Indoor  |        |
      | Outdoor |        |
    And I am logged in to the Admin App
    When I open "/admin/categories"
    And I search the "Categories" list for "ind"
    And the "Categories" list shows only "Indoor" in "Name"
    And I reset the "Categories" list
    Then the "Categories" list shows only "Indoor, Outdoor" in "Name"
    And the search box of the "Categories" list is empty

  # Exactly the steps in the bug report. user2 must be able to log in.
  @BUG-011 @needs-review
  Scenario: BUG-011 A second client does not see the purchases of the first (steps from the report)
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name        | category | price  | quantity |
      | Boston Fern | Ferns    | 200.00 | 20       |
    And these sales exist:
      | plant       | quantity | customer |
      | Boston Fern | 1        | user     |
    And client "user2" is registered with password "User2@123"
    And I am logged in to the Client App as "user2"
    When I open "/client/purchases"
    Then the "My Purchases" list says "You have not made any purchases yet."

  # The same rule from the other side: the purchase of user2 must not be shown to user.
  @BUG-011 @known-bug
  Scenario: BUG-011 My Purchases shows only the purchases of the logged-in client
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
    And I am logged in to the Client App as "user"
    When I open "/client/purchases"
    Then the "My Purchases" list shows only "Boston Fern" in "Plant"

  @BUG-012 @known-bug
  Scenario Outline: BUG-012 The Total Price for quantity <quantity> is <total>
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name            | category | price  | quantity |
      | Maidenhair Fern | Ferns    | 100.00 | 30       |
    And I am logged in to the Client App as "user"
    When I open "/client/plants"
    And I click Buy on "Maidenhair Fern"
    And I enter the quantity "<quantity>"
    Then the Total Price is "<total>"

    Examples:
      | quantity | total    |
      | 10       | 1,000.00 |
      | 11       | 1,100.00 |

  @BUG-012
  Scenario: BUG-012 The Total Price for quantity 9 is 900.00
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name            | category | price  | quantity |
      | Maidenhair Fern | Ferns    | 100.00 | 30       |
    And I am logged in to the Client App as "user"
    When I open "/client/plants"
    And I click Buy on "Maidenhair Fern"
    And I enter the quantity "9"
    Then the Total Price is "900.00"

  @BUG-013 @known-bug
  Scenario: BUG-013 The purchase date is shown in Sri Lanka time
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name        | category | price  | quantity |
      | Boston Fern | Ferns    | 200.00 | 20       |
    And these sales exist:
      | plant       | quantity | customer |
      | Boston Fern | 1        | user     |
    And I am logged in to the Client App as "user"
    When I open "/client/purchases"
    Then the purchase date of "Boston Fern" is shown in Sri Lanka time

  @BUG-014 @known-bug
  Scenario: BUG-014 The Admin top bar shows the correct name
    Given I am logged in to the Admin App
    When I open "/admin/dashboard"
    Then the Admin top bar shows "QA Training App · Admin"
