@m1 @api @225008T
Feature: M1 Access control and general API rules - API
  Tokens, roles and the rules that apply to every API (SRS 4.1, 4.2, 4.4, 4.6, 4.8)

  @API_M01_001
  Scenario: API_M01_001 Admin API refuses a request without a token
    When I send GET "/api/admin/categories" as guest
    Then the response is 401 with the message "Authentication required"

  @API_M01_002
  Scenario: API_M01_002 Admin API refuses an invalid token
    When I send GET "/api/admin/categories" with token "abc.invalid.token"
    Then the response is 401 with the message "Invalid or expired token"

  @API_M01_003
  Scenario: API_M01_003 Admin API refuses a Client token
    When I send GET "/api/admin/categories" as client
    Then the response is 403 with the message "You do not have permission to access this resource"

  @API_M01_004
  Scenario: API_M01_004 Admin API accepts an Admin token
    When I send GET "/api/admin/categories" as admin
    Then the response is 200 with the message "Categories retrieved successfully"

  @API_M01_005
  Scenario: API_M01_005 Client Protected API refuses a request without a token
    When I send GET "/api/client/purchases" as guest
    Then the response is 401 with the message "Authentication required"

  @API_M01_006
  Scenario: API_M01_006 Client Protected API refuses an Admin token
    When I send GET "/api/client/purchases" as admin
    Then the response is 403 with the message "You do not have permission to access this resource"

  @API_M01_007
  Scenario: API_M01_007 Client Protected API accepts a Client token
    When I send GET "/api/client/purchases" as client
    Then the response is 200 with the message "Purchases retrieved successfully"

  @API_M01_008
  Scenario: API_M01_008 Client Public API accepts a Guest
    When I send GET "/api/client/public/plants" as guest
    Then the response is 200 with the message "Plants retrieved successfully"

  @API_M01_009
  Scenario: API_M01_009 Client Public API ignores an invalid token
    When I send GET "/api/client/public/plants" with token "abc.invalid.token"
    Then the response is 200 with the message "Plants retrieved successfully"

  @API_M01_010
  Scenario: API_M01_010 An Admin token stops working after logout
    When I send POST "/api/admin/auth/logout" as admin
    Then the response is 200 with the message "You have been logged out successfully."
    When I send GET "/api/admin/categories" as admin
    Then the response is 401 with the message "Invalid or expired token"

  @API_M01_011
  Scenario: API_M01_011 A Client token stops working after logout
    When I send POST "/api/client/auth/logout" as client
    Then the response is 200 with the message "You have been logged out successfully."
    When I send GET "/api/client/purchases" as client
    Then the response is 401 with the message "Invalid or expired token"

  @API_M01_012 @needs-review
  Scenario: API_M01_012 A Client token stops working when the Client is deactivated
    # Needs review: in the Task 3 app a newly registered client cannot log in (404 "User not found"). Not in the bug report yet.
    Given client "m1_client1" is registered with password "M1Client@1"
    And client "m1_client1" has logged in and the token is saved as "m1 token"
    When I send PATCH "/api/admin/users/{user:m1_client1}/deactivate" as admin
    Then the response is 200 with the message "User deactivated successfully."
    When I send GET "/api/client/purchases" with token "m1 token"
    Then the response is 401 with the message "Your account is inactive. Please contact support."

  @API_M01_013 @needs-review
  Scenario: API_M01_013 An old token stays refused after the Client is reactivated
    # Needs review: in the Task 3 app a newly registered client cannot log in (404 "User not found"). Not in the bug report yet.
    Given client "m1_client1" is registered with password "M1Client@1"
    And client "m1_client1" has logged in and the token is saved as "m1 token"
    And the Admin deactivates client "m1_client1"
    When I send PATCH "/api/admin/users/{user:m1_client1}/activate" as admin
    Then the response is 200 with the message "User activated successfully."
    When I send GET "/api/client/purchases" with token "m1 token"
    Then the response is 401 and success is false

  @API_M01_014
  Scenario: API_M01_014 The health endpoint reports the application and database are up
    When I send GET "/api/health" as guest
    Then the response is 200 with the message "Application is running"
    And the response data includes:
      """
      { "database": "UP", "status": "UP" }
      """

  @API_M01_015
  Scenario: API_M01_015 An unsupported HTTP method returns 405
    When I send DELETE "/api/health" as guest
    Then the response is 405 with the message "Method DELETE is not supported for this endpoint"

  @API_M01_016
  Scenario: API_M01_016 A body that is not JSON returns 415
    When I send POST "/api/admin/categories" as admin with the plain text "name=Indoor"
    Then the response is 415 with the message "Content-Type must be application/json"

  @API_M01_017
  Scenario: API_M01_017 A URL that does not exist returns 404
    When I send GET "/api/admin/xyz" as admin
    Then the response is 404 with the message "Resource not found"

  @API_M01_018
  Scenario: API_M01_018 Page -1 is refused in a list request
    When I send GET "/api/admin/users?page=-1" as admin
    Then the response is 400 with the message "Page must be 1 or greater"

  @API_M01_019
  Scenario: API_M01_019 Size 150 is refused in a list request
    When I send GET "/api/admin/users?size=150" as admin
    Then the response is 400 with the message "Size must be between 1 and 100"
