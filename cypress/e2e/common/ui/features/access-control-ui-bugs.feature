@m1 @ui @bug-report @225008T
Feature: M1 Bug report tests (UI) - access control
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  @BUG-019 @known-bug
  Scenario: BUG-019 The session expired message is shown after a logout in another tab
    Given I am logged in to the Admin App
    When I open "/admin/dashboard"
    And the page heading is "Dashboard"
    And the Admin logs out in another tab
    And I click "Categories" in the Admin menu
    Then I am on the page "/admin/login"
    And I see the warning "Your session has expired. Please log in again."

  @BUG-020 @known-bug
  Scenario Outline: BUG-020 A return address outside the Client App is ignored: <address>
    When I open "/client/login?returnTo=<address>"
    And I log in with username "user" and password "User@123"
    Then I am on the page "/client/plants"

    Examples:
      | address                          |
      | /client/../admin                 |
      | /client/../swagger-ui/index.html |
