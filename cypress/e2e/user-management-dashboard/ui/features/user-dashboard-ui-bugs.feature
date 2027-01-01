@m5 @ui @bug-report @225065M
Feature: M5 Bug report tests (UI) - reported by 225065M
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  Background:
    Given I am logged in to the Admin App

  @BUG-009 @known-bug
  Scenario: BUG-009 View users on the Dashboard opens the Users page
    When I open "/admin/dashboard"
    And I click "View users" on the Dashboard
    Then I am on the page "/admin/users"
    And the page heading is "Users"
