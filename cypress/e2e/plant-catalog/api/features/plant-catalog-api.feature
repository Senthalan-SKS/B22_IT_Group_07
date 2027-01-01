@m6 @api @225009X
Feature: M6 Client App - API
  Catalog, plant details and purchases through the API (SRS 4.5 to 4.9, 7.3 to 7.6)

  Background:
    Given the plant catalog test data exists

  @API_M06_001
  Scenario: API_M06_001 The catalog returns 12 of 14 plants sorted by name
    When I send GET "/api/client/public/plants" as guest
    Then the response is 200 and success is true
    And the listed "name" values are "Aloe Vera, Buy Test Plant, Concurrent Plant, Filler Plant 01, Filler Plant 02, Filler Plant 03, Filler Plant 04, Filler Plant 05, Jade Plant, Last Item Plant, Peace Lily, Rose Bush"
    And the response data includes:
      """
      { "page": 1, "size": 12, "totalElements": 14, "totalPages": 2 }
      """

  @API_M06_002
  Scenario: API_M06_002 Page 2 has the rest and a later page is empty
    When I send GET "/api/client/public/plants?page=2" as guest
    Then the response status is 200
    And the listed "name" values are "Snake Plant, Stale Stock Plant"
    When I send GET "/api/client/public/plants?page=99" as guest
    Then the response is 200 and success is true
    And the list is empty

  @API_M06_003
  Scenario: API_M06_003 Search finds part of a name in any letter case
    When I send GET "/api/client/public/plants?search=LIL" as guest
    Then the response status is 200
    And the listed "name" values are "Peace Lily"
    When I send GET "/api/client/public/plants?search=aloe" as guest
    Then the response status is 200
    And the listed "name" values are "Aloe Vera"

  @API_M06_004
  Scenario: API_M06_004 The % and _ characters are searched as normal characters
    # %25 is how % is written inside a URL.
    When I send GET "/api/client/public/plants?search=%25" as guest
    Then the response status is 200
    And the list is empty
    When I send GET "/api/client/public/plants?search=Al_e" as guest
    Then the response status is 200
    And the list is empty

  @API_M06_005
  Scenario: API_M06_005 The catalog can be filtered by a main category
    When I send GET "/api/client/public/plants?categoryId={category:Indoor}" as guest
    Then the response status is 200
    And the listed "name" values are "Aloe Vera, Buy Test Plant, Concurrent Plant, Jade Plant, Last Item Plant, Peace Lily, Snake Plant, Stale Stock Plant"

  @API_M06_006
  Scenario: API_M06_006 The catalog can be filtered by a sub-category
    When I send GET "/api/client/public/plants?categoryId={category:Succulent}" as guest
    Then the response status is 200
    And the listed "name" values are "Aloe Vera, Jade Plant, Stale Stock Plant"

  @API_M06_007
  Scenario: API_M06_007 The catalog can be sorted by price descending
    When I send GET "/api/client/public/plants?sortBy=price&sortDir=desc" as guest
    Then the response status is 200
    And the list is sorted by "price" descending
    And the listed "name" values are "Buy Test Plant, Snake Plant, Peace Lily, Last Item Plant, Rose Bush, Jade Plant, Stale Stock Plant, Aloe Vera, Concurrent Plant, Filler Plant 01, Filler Plant 02, Filler Plant 03"

  @API_M06_008
  Scenario: API_M06_008 A sort field that is not allowed is refused
    When I send GET "/api/client/public/plants?sortBy=quantity" as guest
    Then the response is 400 and success is false
    And the message starts with "Invalid sortBy value. Allowed: " and lists "name, price"
    And the response has no data

  @API_M06_009
  Scenario: API_M06_009 A plant without stock does not reveal a quantity
    When I send GET "/api/client/public/plants?search=Rose" as guest
    Then the response status is 200
    And the list contains a record with:
      """
      { "name": "Rose Bush", "stockLabel": "Out of Stock", "availableQuantity": null, "canBuy": false }
      """

  @API_M06_010
  Scenario: API_M06_010 Stock from 1 to 4 reveals the exact quantity
    When I send GET "/api/client/public/plants?search=Snake" as guest
    Then the list contains a record with:
      """
      { "name": "Snake Plant", "stockLabel": "Only 4 left", "availableQuantity": 4 }
      """
    When I send GET "/api/client/public/plants?search=Jade" as guest
    Then the list contains a record with:
      """
      { "name": "Jade Plant", "stockLabel": "Only 1 left", "availableQuantity": 1 }
      """

  @API_M06_011
  Scenario: API_M06_011 Stock of 5 or more does not reveal the quantity
    When I send GET "/api/client/public/plants?search=Aloe" as guest
    Then the list contains a record with:
      """
      { "name": "Aloe Vera", "stockLabel": "In Stock", "availableQuantity": null }
      """
    When I send GET "/api/client/public/plants?search=Lily" as guest
    Then the list contains a record with:
      """
      { "name": "Peace Lily", "stockLabel": "In Stock", "availableQuantity": null }
      """

  @API_M06_012
  Scenario: API_M06_012 The category filter data groups sub-categories
    When I send GET "/api/client/public/categories" as guest
    Then the response is 200 and success is true
    And the response data includes:
      """
      [
        { "name": "Indoor", "subCategories": [ { "name": "Foliage" }, { "name": "Succulent" } ] },
        { "name": "Outdoor", "subCategories": [ { "name": "Shrubs" } ] }
      ]
      """

  @API_M06_013
  Scenario: API_M06_013 The details of a plant can be read
    When I send GET "/api/client/public/plants/{plant:Peace Lily}" as guest
    Then the response is 200 and success is true
    And the response data includes:
      """
      { "name": "Peace Lily", "categoryName": "Foliage", "parentCategoryName": "Indoor", "price": 12.50, "stockLabel": "In Stock", "availableQuantity": null }
      """

  @API_M06_014
  Scenario: API_M06_014 The details of an unknown plant return 404
    When I send GET "/api/client/public/plants/99999" as guest
    Then the response is 404 with the message "Plant not found"
    And the response has no data

  @API_M06_015
  Scenario: API_M06_015 The Buy Plant data shows the exact stock
    When I send GET "/api/client/plants/{plant:Peace Lily}/buy-info" as client
    Then the response is 200 and success is true
    And the response data includes:
      """
      { "plantName": "Peace Lily", "unitPrice": 12.50, "availableStock": 20 }
      """

  @API_M06_016 @BUG-016 @known-bug
  Scenario: API_M06_016 A Client buys a plant
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Buy Test Plant}, "quantity": 1 }
      """
    Then the response is 201 and success is true
    And the response data includes:
      """
      { "plantName": "Buy Test Plant", "quantity": 1, "unitPrice": 20.00, "totalPrice": 20.00 }
      """
    When I send GET "/api/admin/sales" as admin
    Then the list contains a record with:
      """
      { "plantName": "Buy Test Plant", "customer": "user" }
      """
    When I send GET "/api/client/plants/{plant:Buy Test Plant}/buy-info" as client
    Then the response data includes:
      """
      { "availableStock": 9 }
      """

  @API_M06_017
  Scenario: API_M06_017 Buying without a token is refused
    When I send POST "/api/client/purchases" as guest with body:
      """
      { "plantId": {plant:Buy Test Plant}, "quantity": 1 }
      """
    Then the response is 401 with the message "Authentication required"
    And "Buy Test Plant" has 0 sales
    And the stock of "Buy Test Plant" is 10

  @API_M06_018
  Scenario: API_M06_018 A quantity above the stock is refused
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Snake Plant}, "quantity": 5 }
      """
    Then the request is refused with these field errors:
      | quantity | Only 4 items available in stock |
    And the stock of "Snake Plant" is 4
    And "Snake Plant" has 0 sales

  @API_M06_019
  Scenario: API_M06_019 A plant without stock cannot be bought
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Rose Bush}, "quantity": 1 }
      """
    Then the response is 409 with the message "This plant is out of stock"
    And the stock of "Rose Bush" is 0
    And "Rose Bush" has 0 sales

  @API_M06_020
  Scenario: API_M06_020 A quantity of 0 or less is refused
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Peace Lily}, "quantity": 0 }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity must be greater than 0 |
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Peace Lily}, "quantity": -1 }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity must be greater than 0 |
    And the stock of "Peace Lily" is 20
    And "Peace Lily" has 0 sales

  @API_M06_021
  Scenario: API_M06_021 A missing quantity is refused
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Peace Lily} }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity is required |

  @API_M06_022
  Scenario: API_M06_022 A decimal quantity is refused
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Peace Lily}, "quantity": 1.5 }
      """
    Then the request is refused with these field errors:
      | quantity | Quantity must be a whole number |
    And "Peace Lily" has 0 sales

  @API_M06_023 @BUG-016 @known-bug
  Scenario: API_M06_023 A quantity sent as text is accepted
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Buy Test Plant}, "quantity": "3" }
      """
    Then the response is 201 and success is true
    And the response data includes:
      """
      { "quantity": 3, "totalPrice": 60.00 }
      """
    And the stock of "Buy Test Plant" is 7

  @API_M06_024
  Scenario: API_M06_024 A plant that does not exist cannot be bought
    # Corrected: the Task 01 sheet expects 404. Swagger documents 400 with a field error for this request.
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": 99999, "quantity": 1 }
      """
    Then the request is refused with these field errors:
      | plantId | Plant not found |

  @API_M06_025
  Scenario: API_M06_025 The price and customer cannot be set in the request
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Buy Test Plant}, "quantity": 1, "unitPrice": 0.01, "totalPrice": 0.01, "username": "admin" }
      """
    Then the response is 201 and success is true
    And the response data includes:
      """
      { "unitPrice": 20.00, "totalPrice": 20.00 }
      """
    When I send GET "/api/admin/sales" as admin
    Then the list contains a record with:
      """
      { "plantName": "Buy Test Plant", "customer": "user" }
      """

  @API_M06_026 @BUG-016 @known-bug
  Scenario: API_M06_026 Only one of two simultaneous purchases of the last item succeeds
    When I send POST "/api/client/purchases" as client 2 times at the same moment with body:
      """
      { "plantId": {plant:Concurrent Plant}, "quantity": 1 }
      """
    Then one request returns 201 and the other returns 409
    And the refused request has the message "This plant is out of stock"
    And the stock of "Concurrent Plant" is 0
    And "Concurrent Plant" has 1 sale
