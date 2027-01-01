@m5 @api @225065M
Feature: M5 User management and Dashboard - API
  Client users and dashboard figures through the API (SRS 4.2, 4.8, 6.2, 6.6)

  @API_M05_001
  Scenario: API_M05_001 The users list contains clients only
    Given client "m5_client" is registered with password "M5Client@1"
    When I send GET "/api/admin/users" as admin
    Then the response is 200 with the message "Users retrieved successfully"
    And every listed "role" is "CLIENT"
    And no listed "username" is "admin"
    And the list contains a record with:
      """
      { "username": "user", "fullName": "Test Client", "email": "user@qatraining.local", "role": "CLIENT", "status": "ACTIVE" }
      """
    And every listed "registeredAt" is a UTC date and time ending in Z

  @API_M05_002
  Scenario: API_M05_002 The users list without a token is refused
    When I send GET "/api/admin/users" as guest
    Then the response is 401 with the message "Authentication required"

  @API_M05_003
  Scenario: API_M05_003 The users list with a Client token is refused
    When I send GET "/api/admin/users" as client
    Then the response is 403 with the message "You do not have permission to access this resource"

  @API_M05_004
  Scenario: API_M05_004 Search finds part of a username or email in any letter case
    Given client "m5_client" is registered with password "M5Client@1"
    When I send GET "/api/admin/users?search=USER" as admin
    Then the response status is 200
    And every listed "username or email" contains "USER" in any letter case
    And the listed "username" values are "user"

  @API_M05_005
  Scenario: API_M05_005 The Inactive filter returns only inactive clients
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I send GET "/api/admin/users?status=INACTIVE" as admin
    Then the response status is 200
    And every listed "status" is "INACTIVE"
    And the listed "username" values are "m5_client"

  @API_M05_006
  Scenario: API_M05_006 Clients can be sorted by username ascending
    Given client "zoe_m5" is registered with password "M5Client@1"
    And client "anna_m5" is registered with password "M5Client@1"
    When I send GET "/api/admin/users?sortBy=username&sortDir=asc" as admin
    Then the response status is 200
    And the listed "username" values are "anna_m5, user, zoe_m5"

  @API_M05_007
  Scenario: API_M05_007 Size 101 is refused
    When I send GET "/api/admin/users?size=101" as admin
    Then the response is 400 with the message "Size must be between 1 and 100"

  @API_M05_008
  Scenario: API_M05_008 An active client can be deactivated
    Given the ID of user "user" is known
    When I send PATCH "/api/admin/users/{user:user}/deactivate" as admin
    Then the response is 200 with the message "User deactivated successfully."
    When I send GET "/api/admin/users?search=user" as admin
    Then the response is 200 with the message "Users retrieved successfully"
    And the list contains a record with:
      """
      { "username": "user", "status": "INACTIVE" }
      """

  @API_M05_009
  Scenario: API_M05_009 An inactive client cannot be deactivated again
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I send PATCH "/api/admin/users/{user:m5_client}/deactivate" as admin
    Then the response is 409 with the message "User is already inactive"

  @API_M05_010
  Scenario: API_M05_010 An inactive client can be activated
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I send PATCH "/api/admin/users/{user:m5_client}/activate" as admin
    Then the response is 200 with the message "User activated successfully."
    When I send GET "/api/admin/users?search=m5_client" as admin
    Then the list contains a record with:
      """
      { "username": "m5_client", "status": "ACTIVE" }
      """

  @API_M05_011
  Scenario: API_M05_011 The Admin account cannot be deactivated
    # The admin account always has ID 1, because the app creates it first on a new database.
    When I send PATCH "/api/admin/users/1/deactivate" as admin
    Then the response is 404 with the message "User not found"

  @API_M05_012
  Scenario: API_M05_012 The token of a deactivated client is refused
    Given client "user" has logged in and the token is saved as "client token"
    And the Admin deactivates client "user"
    When I send GET "/api/client/purchases" with token "client token"
    Then the response is 401 with the message "Your account is inactive. Please contact support."

  @API_M05_013
  Scenario: API_M05_013 Low stock counts quantity 0 and 4 but not 5
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
    And these plants exist:
      | name     | category | price | quantity |
      | Qty Zero | Ferns    | 10.00 | 0        |
      | Qty Four | Ferns    | 10.00 | 4        |
      | Qty Five | Ferns    | 10.00 | 5        |
    When I send GET "/api/admin/dashboard/summary" as admin
    Then the response status is 200
    And the response data includes:
      """
      { "plants": { "total": 3, "lowStock": 2 } }
      """
    And the dashboard low stock count equals the number of plants below 5

  @API_M05_014
  Scenario: API_M05_014 Client user counts do not include the Admin
    Given client "m5_client" is registered with password "M5Client@1"
    And the Admin deactivates client "m5_client"
    When I send GET "/api/admin/dashboard/summary" as admin
    Then the response status is 200
    And the response data includes:
      """
      { "users": { "total": 2, "active": 1, "inactive": 1 } }
      """
    And the dashboard client total equals active plus inactive and the users list total

  @API_M05_015
  Scenario: API_M05_015 The Dashboard with a Client token is refused
    When I send GET "/api/admin/dashboard/summary" as client
    Then the response is 403 with the message "You do not have permission to access this resource"
