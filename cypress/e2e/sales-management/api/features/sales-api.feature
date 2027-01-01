@m4 @api @225046G
Feature: M4 Sales management - API
  Selling, listing and deleting sales through the API (SRS 4.5 to 4.9, 6.5)

  Background:
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Cactus | Indoor |
    And these plants exist:
      | name          | category | price | quantity |
      | Prickly Pears | Cactus   | 10.50 | 5        |

  @API_M04_001
  Scenario: API_M04_001 A plant can be sold
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 2 }
      """
    Then the response is 201 with the message "Sale completed successfully"
    And the response data includes:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 2, "customer": "Admin" }
      """

  @API_M04_002
  Scenario: API_M04_002 Total price is unit price times quantity
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 2 }
      """
    Then the response is 201 with the message "Sale completed successfully"
    And the response data includes:
      """
      { "unitPrice": 10.50, "totalPrice": 21.00 }
      """

  @API_M04_003
  Scenario: API_M04_003 The stock goes down by the sold quantity
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 2 }
      """
    Then the response is 201 with the message "Sale completed successfully"
    And the stock of "Prickly Pears" is 3

  @API_M04_004
  Scenario: API_M04_004 The whole stock can be sold
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 5 }
      """
    Then the response is 201 with the message "Sale completed successfully"
    And the response data includes:
      """
      { "quantity": 5, "totalPrice": 52.50 }
      """

  @API_M04_005
  Scenario: API_M04_005 A quantity sent as text is accepted
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": "3" }
      """
    Then the response is 201 with the message "Sale completed successfully"
    And the response data includes:
      """
      { "quantity": 3 }
      """

  @API_M04_006
  Scenario: API_M04_006 A missing plant ID is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "quantity": 2 }
      """
    Then the request is refused with these field errors:
      | plantId | Plant is required |

  @API_M04_007
  Scenario: API_M04_007 A plant ID that is not a number is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": "abc", "quantity": 2 }
      """
    Then the request is refused with these field errors:
      | plantId | Plant must be a valid plant ID |

  @API_M04_008
  Scenario: API_M04_008 A plant ID that does not exist is refused
    # Corrected: the Task 01 sheet expects 404. Swagger documents 400 with a field error for this request.
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": 99999, "quantity": 1 }
      """
    Then the request is refused with these field errors:
      | plantId | Plant not found |

  @API_M04_009
  Scenario: API_M04_009 A missing quantity is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears} }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity is required |

  @API_M04_010
  Scenario: API_M04_010 A quantity of 0 is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 0 }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity must be greater than 0 |

  @API_M04_011
  Scenario: API_M04_011 A decimal quantity is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 1.5 }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity must be a whole number |

  @API_M04_012
  Scenario: API_M04_012 A quantity above the stock is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 6 }
      """
    Then the request is refused with these field errors:
      | quantity | Only 5 items available in stock |

  @API_M04_013
  Scenario: API_M04_013 A plant without stock cannot be sold
    Given these plants exist:
      | name      | category | price | quantity |
      | Out Plant | Cactus   | 5.00  | 0        |
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Out Plant}, "quantity": 1 }
      """
    Then the response is 409 with the message "This plant is out of stock"

  @API_M04_014
  Scenario: API_M04_014 A refused sale does not change the stock
    When I send POST "/api/admin/sales" as admin with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 6 }
      """
    Then the response status is 400
    And the stock of "Prickly Pears" is 5

  @API_M04_015
  Scenario: API_M04_015 A body that is not JSON is refused
    When I send POST "/api/admin/sales" as admin with the plain text "plantId=1&quantity=2"
    Then the response is 415 with the message "Content-Type must be application/json"

  @API_M04_016
  Scenario: API_M04_016 Broken JSON is refused
    When I send POST "/api/admin/sales" as admin with body:
      """
      {"plantId": 1, "quantity":
      """
    Then the response is 400 and success is false

  @API_M04_017
  Scenario: API_M04_017 Selling without a token is refused
    When I send POST "/api/admin/sales" as guest with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 1 }
      """
    Then the response is 401 with the message "Authentication required"

  @API_M04_018
  Scenario: API_M04_018 Selling with an invalid token is refused
    When I send POST "/api/admin/sales" with token "abc123" and body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 1 }
      """
    Then the response is 401 with the message "Invalid or expired token"

  @API_M04_019
  Scenario: API_M04_019 Selling with a Client token is refused
    When I send POST "/api/admin/sales" as client with body:
      """
      { "plantId": {plant:Prickly Pears}, "quantity": 1 }
      """
    Then the response is 403 with the message "You do not have permission to access this resource"

  @API_M04_020
  Scenario: API_M04_020 The newest sale is listed first
    Given these sales exist:
      | plant         | quantity | customer | sold on          |
      | Prickly Pears | 1        | Admin    | 2026-11-25 08:00 |
      | Prickly Pears | 2        | Admin    | 2026-11-20 08:00 |
    When I send GET "/api/admin/sales" as admin
    Then the response is 200 with the message "Sales retrieved successfully"
    And the list is sorted by "soldDate" descending
    And the listed "quantity" values are "1, 2"

  @API_M04_021
  Scenario: API_M04_021 The sold date is UTC in ISO 8601 format
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
    When I send GET "/api/admin/sales" as admin
    Then the response status is 200
    And every listed "soldDate" is a UTC date and time ending in Z

  @API_M04_022
  Scenario: API_M04_022 A Client purchase appears with the username
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | user     |
    When I send GET "/api/admin/sales" as admin
    Then the response status is 200
    And the list contains a record with:
      """
      { "plantName": "Prickly Pears", "customer": "user", "customerType": "CLIENT" }
      """

  @API_M04_023
  Scenario: API_M04_023 A later price change does not change an existing sale
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
    And the price of "Prickly Pears" is changed to "12.00"
    When I send GET "/api/admin/sales" as admin
    Then the response status is 200
    And the list contains a record with:
      """
      { "plantName": "Prickly Pears", "unitPrice": 10.50, "totalPrice": 21.00 }
      """

  @API_M04_024
  Scenario: API_M04_024 Sales can be filtered to Client purchases
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
      | Prickly Pears | 2        | user     |
    When I send GET "/api/admin/sales?customerType=CLIENT" as admin
    Then the response status is 200
    And every listed "customerType" is "CLIENT"

  @API_M04_025
  Scenario: API_M04_025 Sales can be filtered to Admin sales
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
      | Prickly Pears | 2        | user     |
    When I send GET "/api/admin/sales?customerType=ADMIN" as admin
    Then the response status is 200
    And every listed "customerType" is "ADMIN"
    And every listed "customer" is "Admin"

  @API_M04_026
  Scenario: API_M04_026 Search by plant name works in any letter case
    Given these plants exist:
      | name   | category | price | quantity |
      | Papaya | Cactus   | 4.00  | 20       |
    And these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
      | Papaya        | 1        | Admin    |
    When I send GET "/api/admin/sales?search=pRiCkLy" as admin
    Then the response status is 200
    And the listed "plantName" values are "Prickly Pears"

  @API_M04_027
  Scenario: API_M04_027 Search for admin finds only the Admin sales
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
      | Prickly Pears | 2        | user     |
    When I send GET "/api/admin/sales?search=admin" as admin
    Then the response status is 200
    And every listed "customer" is "Admin"

  @API_M04_028
  Scenario: API_M04_028 The % character is searched as a normal character
    # %25 is how % is written inside a URL.
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
    When I send GET "/api/admin/sales?search=%25" as admin
    Then the response status is 200
    And the list is empty

  @API_M04_029
  Scenario: API_M04_029 Sales can be filtered by date, both dates included
    # The sold date cannot be chosen through the API, so the sale is created and then dated in the database.
    Given these sales exist:
      | plant         | quantity | customer | sold on          |
      | Prickly Pears | 1        | Admin    | 2026-11-23 06:00 |
      | Prickly Pears | 2        | Admin    | 2026-11-25 06:00 |
    When I send GET "/api/admin/sales?soldFrom=2026-11-23&soldTo=2026-11-23" as admin
    Then the response status is 200
    And the listed "quantity" values are "1"

  @API_M04_030
  Scenario: API_M04_030 Sales can be sorted by total price ascending
    Given these plants exist:
      | name   | category | price | quantity |
      | Papaya | Cactus   | 4.00  | 20       |
    And these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
      | Papaya        | 1        | Admin    |
      | Papaya        | 3        | Admin    |
    When I send GET "/api/admin/sales?sortBy=totalPrice&sortDir=asc" as admin
    Then the response status is 200
    And the listed "totalPrice" values are "4, 12, 21"

  @API_M04_031
  Scenario: API_M04_031 An unknown sort field is refused
    When I send GET "/api/admin/sales?sortBy=invalid" as admin
    Then the response is 400 and success is false
    And the message starts with "Invalid sortBy value. Allowed: " and lists "plantName, quantity, totalPrice, soldDate"

  @API_M04_032
  Scenario: API_M04_032 An unknown sort direction is refused
    When I send GET "/api/admin/sales?sortDir=up" as admin
    Then the response is 400 with the message "Invalid sortDir value. Allowed: asc, desc"

  @API_M04_033
  Scenario: API_M04_033 Page 0 is refused
    When I send GET "/api/admin/sales?page=0" as admin
    Then the response is 400 with the message "Page must be 1 or greater"

  @API_M04_034
  Scenario: API_M04_034 Size 101 is refused
    When I send GET "/api/admin/sales?size=101" as admin
    Then the response is 400 with the message "Size must be between 1 and 100"

  @API_M04_035
  Scenario: API_M04_035 A page after the last page is empty
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 1        | Admin    |
    When I send GET "/api/admin/sales?page=50&size=10" as admin
    Then the response status is 200
    And the list is empty

  @API_M04_036
  Scenario: API_M04_036 soldFrom after soldTo is refused
    When I send GET "/api/admin/sales?soldFrom=2026-11-25&soldTo=2026-11-20" as admin
    Then the response is 400 with the message "soldFrom must be on or before soldTo"

  @API_M04_037
  Scenario: API_M04_037 Listing without a token is refused
    When I send GET "/api/admin/sales" as guest
    Then the response is 401 with the message "Authentication required"

  @API_M04_038
  Scenario: API_M04_038 Listing with a Client token is refused
    When I send GET "/api/admin/sales" as client
    Then the response is 403 with the message "You do not have permission to access this resource"

  @API_M04_039
  Scenario: API_M04_039 An unsupported HTTP method is refused
    When I send PUT "/api/admin/sales" as admin
    Then the response is 405 with the message "Method PUT is not supported for this endpoint"

  @API_M04_040
  Scenario: API_M04_040 A sale can be deleted
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
    When I send DELETE "/api/admin/sales/{sale:Prickly Pears}" as admin
    Then the response is 200 with the message "Sale deleted successfully"

  @API_M04_041
  Scenario: API_M04_041 Deleting a sale returns the stock
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
    And the stock of "Prickly Pears" is 3
    When I send DELETE "/api/admin/sales/{sale:Prickly Pears}" as admin
    Then the response status is 200
    And the stock of "Prickly Pears" is 5

  @API_M04_042
  Scenario: API_M04_042 A sale that does not exist cannot be deleted
    When I send DELETE "/api/admin/sales/99999" as admin
    Then the response is 404 with the message "Sale not found"

  @API_M04_043
  Scenario: API_M04_043 A sale cannot be deleted twice
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
    And the sale of "Prickly Pears" has been deleted
    When I send DELETE "/api/admin/sales/{sale:Prickly Pears}" as admin
    Then the response is 404 with the message "Sale not found"

  @API_M04_044
  Scenario: API_M04_044 Deleting without a token is refused
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
    When I send DELETE "/api/admin/sales/{sale:Prickly Pears}" as guest
    Then the response is 401 with the message "Authentication required"

  @API_M04_045
  Scenario: API_M04_045 Deleting with a Client token is refused
    Given these sales exist:
      | plant         | quantity | customer |
      | Prickly Pears | 2        | Admin    |
    When I send DELETE "/api/admin/sales/{sale:Prickly Pears}" as client
    Then the response is 403 with the message "You do not have permission to access this resource"
