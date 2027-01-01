@m5 @ui @225065M
Feature: M5 User management and Dashboard - UI
  The client user list, activation and deactivation, and the Dashboard counts (SRS 6.2, 6.6)

  Background:
    Given I am logged in to the Admin App

  @UI_M05_001
  Scenario: UI_M05_001 The user list shows every required column
    When I open "/admin/users"
    Then the "Users" list has the columns "Username, Full Name, Email, Registered Date, Status, Action"
    And "user" in the "Users" list has:
      | Username  | user                  |
      | Full Name | Test Client           |
      | Email     | user@qatraining.local |
      | Status    | Active                |
    And the "Registered Date" of "user" in the "Users" list is filled in
    And the "Deactivate" action is available for "user" in the "Users" list

  @UI_M05_002
  Scenario: UI_M05_002 Admin accounts are not listed
    When I open "/admin/users"
    And I search the "Users" list for "admin"
    Then the "Users" list says "No users found"

  @UI_M05_003
  Scenario: UI_M05_003 Active is a green badge and Inactive is a grey badge
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I open "/admin/users"
    Then the "Status" badge of "user" in the "Users" list is "Active" in green
    And the "Status" badge of "m5_client" in the "Users" list is "Inactive" in grey

  @UI_M05_004
  Scenario: UI_M05_004 Search finds part of an email in any letter case
    Given client "m5_client" is registered with password "M5Client@1"
    When I open "/admin/users"
    And I search the "Users" list for "USER@QATRAINING"
    Then the "Users" list shows only "user" in "Username"
    And every "Email" in the "Users" list contains "USER@QATRAINING" in any letter case

  @UI_M05_005
  Scenario: UI_M05_005 The Inactive filter shows only inactive clients
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I open "/admin/users"
    And I filter the "Users" list by "Status" = "Inactive"
    Then the "Users" list shows only "m5_client" in "Username"
    And the "Status" badge of "m5_client" in the "Users" list is "Inactive" in grey

  @UI_M05_006
  Scenario: UI_M05_006 A search with no match says so
    When I open "/admin/users"
    And I search the "Users" list for "zzzznobody"
    Then the "Users" list says "No users found"

  @UI_M05_007
  Scenario: UI_M05_007 Deactivate asks for confirmation with the username
    When I open "/admin/users"
    And I click "Deactivate" for "user" in the "Users" list
    Then a confirmation prompt asks "Are you sure you want to deactivate user?"
    And "user" in the "Users" list has:
      | Status | Active |

  @UI_M05_008
  Scenario: UI_M05_008 An active client is deactivated after confirming
    When I open "/admin/users"
    And I click "Deactivate" for "user" in the "Users" list
    And I confirm the prompt
    Then I see the success message "User deactivated successfully."
    And the "Status" badge of "user" in the "Users" list is "Inactive" in grey
    And the "Activate" action is available for "user" in the "Users" list

  @UI_M05_009 @BUG-008 @known-bug
  Scenario: UI_M05_009 Cancelling the prompt changes nothing
    When I open "/admin/users"
    And I click "Deactivate" for "user" in the "Users" list
    And I cancel the prompt
    Then the "Status" badge of "user" in the "Users" list is "Active" in green
    And no message is shown

  @UI_M05_010
  Scenario: UI_M05_010 An inactive client is activated without a prompt
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I open "/admin/users"
    And I click "Activate" for "m5_client" in the "Users" list
    Then no confirmation prompt is shown
    And I see the success message "User activated successfully."
    And the "Status" badge of "m5_client" in the "Users" list is "Active" in green

  # The Admin App and the Client App keep separate sessions in one browser (SRS 3.4),
  # so one browser can play both Browser A and Browser B.
  @UI_M05_011
  Scenario: UI_M05_011 A logged-in client is logged out when the Admin deactivates the account
    Given I am logged in to the Client App as "user"
    When I open "/client/purchases"
    And the page heading is "My Purchases"
    And I open "/admin/users"
    And I click "Deactivate" for "user" in the "Users" list
    And I confirm the prompt
    And I see the success message "User deactivated successfully."
    And I open "/client/purchases"
    Then I am on the page "/client/login"
    And I see the warning "Your account is inactive. Please contact support."

  @UI_M05_012
  Scenario: UI_M05_012 The Dashboard counts clients like the Users page
    Given client "m5_client" is registered with password "M5Client@1"
    And client "m5_client2" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I open "/admin/users"
    And I count the rows of the Users list for the status filters All, Active and Inactive
    And I open "/admin/dashboard"
    Then the Client Users figures equal those counts

  @UI_M05_013
  Scenario: UI_M05_013 Plants with quantity 0 and 4 count as low stock and 5 does not
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And I note the Dashboard figures
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Qty Zero |
      | Category | Ferns    |
      | Price    | 10       |
      | Quantity | 0        |
    And I submit the "Plant" form
    And I see the success message "Plant created successfully"
    And I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Qty Four |
      | Category | Ferns    |
      | Price    | 10       |
      | Quantity | 4        |
    And I submit the "Plant" form
    And I see the success message "Plant created successfully"
    And I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Qty Five |
      | Category | Ferns    |
      | Price    | 10       |
      | Quantity | 5        |
    And I submit the "Plant" form
    And I see the success message "Plant created successfully"
    Then the Low badge is shown for "Qty Zero"
    And the Low badge is shown for "Qty Four"
    And the Dashboard figures have changed by:
      | Total plants | 3 |
      | Low stock    | 2 |

  @UI_M05_014
  Scenario: UI_M05_014 Total sales and revenue include Admin sales and Client purchases
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name        | category | price | quantity |
      | Boston Fern | Ferns    | 10.50 | 20       |
    And I note the Dashboard figures
    When I open "/admin/sales/new"
    And I fill in the "Sell Plant" form:
      | Plant    | Boston Fern |
      | Quantity | 2           |
    And I submit the "Sell Plant" form
    And I see the success message "Sale completed successfully"
    And I am logged in to the Client App as "user"
    And I open "/client/plants/{plant:Boston Fern}/buy"
    And I enter the quantity "3"
    And I submit the "Buy Plant" form
    And I see the success message "Purchase completed successfully."
    Then the Dashboard figures have changed by:
      | Total sales   | 2     |
      | Total revenue | 52.50 |
    And the Dashboard shows "Total revenue" as "52.50"

  @UI_M05_015
  Scenario: UI_M05_015 New main and sub-categories are counted
    Given I note the Dashboard figures
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name | M5 Main |
    And I submit the "Category" form
    And I see the success message "Category created successfully"
    And I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | M5 Sub  |
      | Parent Category | M5 Main |
    And I submit the "Category" form
    And I see the success message "Category created successfully"
    Then the "Categories" list shows only "M5 Main, M5 Sub" in "Name"
    And the Dashboard figures have changed by:
      | Main categories | 1 |
      | Sub-categories  | 1 |

  @UI_M05_016
  Scenario: UI_M05_016 The newest client is listed first
    Given client "m5_old" is registered with password "M5Client@1"
    And client "m5_new" is registered with password "M5Client@1"
    And client "m5_old" registered on "2026-10-01"
    And client "user" registered on "2026-11-15"
    And client "m5_new" registered on "2026-12-20"
    When I open "/admin/users"
    Then the "Users" list shows only "m5_new, user, m5_old" in "Username"
    And the "Users" list shows only "20 Dec 2026, 15 Nov 2026, 01 Oct 2026" in "Registered Date"
