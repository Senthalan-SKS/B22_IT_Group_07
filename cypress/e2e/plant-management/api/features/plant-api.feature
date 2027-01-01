@m3 @api @225104J
Feature: M3 Plant management - API
  The same plant rules, checked through the API (SRS 4.5 to 4.8, 6.4)

  Background:
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
      | Palms  | Indoor |

  @API_M03_001
  Scenario: API_M03_001 A plant with valid data is created
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Aloe QA3", "price": 15.50, "quantity": 20, "categoryId": {category:Ferns} }
      """
    Then the response is 201 with the message "Plant created successfully"
    And the response data includes:
      """
      { "name": "Aloe QA3", "price": 15.50, "quantity": 20, "categoryName": "Ferns" }
      """

  @API_M03_002
  Scenario: API_M03_002 An empty name is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "", "price": 10, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | name | Plant name is required |

  @API_M03_003
  Scenario: API_M03_003 A name with 2 characters is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Ab", "price": 10, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | name | Plant name must be between 3 and 25 characters |

  @API_M03_004
  Scenario: API_M03_004 A name with 26 characters is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "price": 10, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | name | Plant name must be between 3 and 25 characters |

  @API_M03_005
  Scenario: API_M03_005 A name with exactly 25 characters is accepted
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "ABCDEFGHIJKLMNOPQRSTUVWXY", "price": 10, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the response is 201 with the message "Plant created successfully"
    And the response data includes:
      """
      { "name": "ABCDEFGHIJKLMNOPQRSTUVWXY" }
      """

  @API_M03_006
  Scenario: API_M03_006 Spaces before and after the name are removed
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "  Cactus QA3  ", "price": 8, "quantity": 4, "categoryId": {category:Ferns} }
      """
    Then the response is 201 with the message "Plant created successfully"
    And the response data includes:
      """
      { "name": "Cactus QA3" }
      """
    When I send GET "/api/admin/plants?search=Cactus QA3" as admin
    Then the listed "name" values are "Cactus QA3"

  @API_M03_007
  Scenario: API_M03_007 A name that exists in another letter case is refused
    # Corrected: the Task 01 sheet expects the text in "message". The API returns it under errors (SRS 4.5).
    Given these plants exist:
      | name     | category | price | quantity |
      | Aloe QA3 | Ferns    | 15.50 | 20       |
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "ALOE qa3", "price": 10, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with status 409 and these field errors:
      | name | Plant name already exists |

  @API_M03_008 @BUG-003 @known-bug
  Scenario: API_M03_008 A price of 0 is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Zero Price", "price": 0, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | price | Price must be greater than 0 |

  @API_M03_009
  Scenario: API_M03_009 A price of exactly 10000.00 is accepted
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Max Price", "price": 10000.00, "quantity": 1, "categoryId": {category:Ferns} }
      """
    Then the response is 201 with the message "Plant created successfully"
    And the response data includes:
      """
      { "name": "Max Price", "price": 10000.00 }
      """

  @API_M03_010
  Scenario: API_M03_010 A price of 10000.01 is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Over Price", "price": 10000.01, "quantity": 1, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | price | Price cannot exceed 10000.00 |

  @API_M03_011
  Scenario: API_M03_011 A price with 3 decimal places is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Decimal Test", "price": 10.555, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | price | Price can have at most 2 decimal places |

  @API_M03_012
  Scenario: API_M03_012 A price of 10.500 is saved as 10.50
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Trail Zero", "price": 10.500, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the response is 201 with the message "Plant created successfully"
    And the response data includes:
      """
      { "name": "Trail Zero", "price": 10.50 }
      """

  @API_M03_013
  Scenario: API_M03_013 A price sent as text is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Text Price", "price": "abc", "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | price | Price must be a number |

  @API_M03_014
  Scenario: API_M03_014 A decimal quantity is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Qty Decimal", "price": 10, "quantity": 2.5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity must be a whole number |

  @API_M03_015
  Scenario: API_M03_015 A negative quantity is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Qty Neg", "price": 10, "quantity": -1, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity cannot be negative |

  @API_M03_016
  Scenario: API_M03_016 A quantity of 0 is accepted
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Zero Stock", "price": 10, "quantity": 0, "categoryId": {category:Ferns} }
      """
    Then the response is 201 with the message "Plant created successfully"
    And the response data includes:
      """
      { "name": "Zero Stock", "quantity": 0 }
      """

  @API_M03_017
  Scenario: API_M03_017 A main category is refused
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Main Cat", "price": 10, "quantity": 5, "categoryId": {category:Indoor} }
      """
    Then the request is refused with these field errors:
      | categoryId | Category must be a sub-category |

  @API_M03_018
  Scenario: API_M03_018 A category that does not exist is refused
    # Corrected: the Task 01 sheet expects 404. Swagger documents 400 with a field error for this request.
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "No Cat", "price": 10, "quantity": 5, "categoryId": 999999 }
      """
    Then the request is refused with these field errors:
      | categoryId | Category not found |

  @API_M03_019
  Scenario: API_M03_019 Several wrong fields give one message each
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "", "price": -5, "quantity": -1, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | name     | Plant name is required       |
      | price    | Price must be greater than 0 |
      | quantity | Quantity cannot be negative  |

  @API_M03_020
  Scenario: API_M03_020 A plant can be updated
    Given these plants exist:
      | name     | category | price | quantity |
      | Aloe QA3 | Ferns    | 15.50 | 20       |
    When I send PUT "/api/admin/plants/{plant:Aloe QA3}" as admin with body:
      """
      { "name": "Aloe QA3 Upd", "price": 18.00, "quantity": 30, "categoryId": {category:Ferns} }
      """
    Then the response is 200 with the message "Plant updated successfully"
    And the response data includes:
      """
      { "name": "Aloe QA3 Upd", "price": 18.00, "quantity": 30 }
      """

  @API_M03_021
  Scenario: API_M03_021 A plant can keep its own name in an update
    Given these plants exist:
      | name     | category | price | quantity |
      | Aloe QA3 | Ferns    | 15.50 | 20       |
    When I send PUT "/api/admin/plants/{plant:Aloe QA3}" as admin with body:
      """
      { "name": "Aloe QA3", "price": 20.00, "quantity": 30, "categoryId": {category:Ferns} }
      """
    Then the response is 200 with the message "Plant updated successfully"

  @API_M03_022
  Scenario: API_M03_022 A plant that does not exist cannot be updated
    When I send PUT "/api/admin/plants/999999" as admin with body:
      """
      { "name": "Aloe QA3 Upd", "price": 18.00, "quantity": 30, "categoryId": {category:Ferns} }
      """
    Then the response is 404 with the message "Plant not found"

  @API_M03_023
  Scenario: API_M03_023 A plant with sales cannot be deleted
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
    And these sales exist:
      | plant    | quantity | customer |
      | Fern QA3 | 1        | Admin    |
    When I send DELETE "/api/admin/plants/{plant:Fern QA3}" as admin
    Then the response is 409 with the message "Plant cannot be deleted because it has sales records."
    When I send GET "/api/admin/plants/{plant:Fern QA3}" as admin
    Then the response status is 200

  @API_M03_024
  Scenario: API_M03_024 A deleted plant cannot be deleted again
    Given these plants exist:
      | name       | category | price | quantity |
      | Temp Plant | Ferns    | 10.00 | 5        |
    When I send DELETE "/api/admin/plants/{plant:Temp Plant}" as admin
    Then the response is 200 with the message "Plant deleted successfully"
    When I send DELETE "/api/admin/plants/{plant:Temp Plant}" as admin
    Then the response is 404 with the message "Plant not found"

  @API_M03_025
  Scenario: API_M03_025 The default list is page 1 with 10 plants sorted by name
    Given 12 plants named "Plant" exist in "Ferns"
    When I send GET "/api/admin/plants" as admin
    Then the response is 200 with the message "Plants retrieved successfully"
    And 10 records are listed
    And the list is sorted by "name" ascending
    And the response data includes:
      """
      { "page": 1 }
      """

  @API_M03_026
  Scenario: API_M03_026 Size 101 is refused
    When I send GET "/api/admin/plants?size=101" as admin
    Then the response is 400 with the message "Size must be between 1 and 100"

  @API_M03_027
  Scenario: API_M03_027 An unknown sort field is refused
    When I send GET "/api/admin/plants?sortBy=colour" as admin
    Then the response is 400 and success is false
    And the message starts with "Invalid sortBy value. Allowed: " and lists "name, price, quantity"

  @API_M03_028
  Scenario: API_M03_028 Search finds part of a name in any letter case
    Given these plants exist:
      | name      | category | price | quantity |
      | Aloe QA3  | Ferns    | 15.50 | 20       |
      | Blue Aloe | Ferns    | 9.00  | 5        |
      | Fern QA3  | Ferns    | 12.50 | 10       |
    When I send GET "/api/admin/plants?search=aLoE" as admin
    Then the response status is 200
    And the listed "name" values are "Aloe QA3, Blue Aloe"

  @API_M03_029
  Scenario: API_M03_029 A main category filter includes its sub-categories
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
      | Palm QA3 | Palms    | 9.00  | 5        |
    When I send GET "/api/admin/plants?categoryId={category:Indoor}" as admin
    Then the response status is 200
    And the listed "name" values are "Fern QA3, Palm QA3"

  @API_M03_030
  Scenario: API_M03_030 A request without a token is refused
    When I send POST "/api/admin/plants" as guest with body:
      """
      { "name": "Aloe QA3", "price": 15.50, "quantity": 20, "categoryId": {category:Ferns} }
      """
    Then the response is 401 with the message "Authentication required"

  @API_M03_031
  Scenario: API_M03_031 A Client token is refused
    Given these plants exist:
      | name     | category | price | quantity |
      | Aloe QA3 | Ferns    | 15.50 | 20       |
    When I send DELETE "/api/admin/plants/{plant:Aloe QA3}" as client
    Then the response is 403 with the message "You do not have permission to access this resource"

  @API_M03_032
  Scenario: API_M03_032 A body that is not JSON is refused
    When I send POST "/api/admin/plants" as admin with the plain text "name=Aloe"
    Then the response is 415 with the message "Content-Type must be application/json"

  @API_M03_033
  Scenario: API_M03_033 An unsupported HTTP method is refused
    Given these plants exist:
      | name     | category | price | quantity |
      | Aloe QA3 | Ferns    | 15.50 | 20       |
    When I send PATCH "/api/admin/plants/{plant:Aloe QA3}" as admin
    Then the response is 405 with the message "Method PATCH is not supported for this endpoint"
