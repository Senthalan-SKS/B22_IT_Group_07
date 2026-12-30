Feature: Admin Login

  Scenario: Successful admin login
    Given I open the admin login page
    When I enter valid admin credentials
    And I click the login button
    Then I should see the admin dashboard