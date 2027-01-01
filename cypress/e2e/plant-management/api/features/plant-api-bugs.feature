@m3 @api @bug-report @225104J
Feature: M3 Bug report tests (API) - reported by 225104J
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  Background:
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |

  @BUG-003 @known-bug
  Scenario: BUG-003 A plant cannot be created with price 0 through the API
    When I send POST "/api/admin/plants" as admin with body:
      """
      { "name": "Zero Price", "price": 0, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | price | Price must be greater than 0 |

  @BUG-003 @known-bug
  Scenario: BUG-003 A plant cannot be changed to price 0 through the API
    Given these plants exist:
      | name       | category | price | quantity |
      | Price Fern | Ferns    | 10.00 | 5        |
    When I send PUT "/api/admin/plants/{plant:Price Fern}" as admin with body:
      """
      { "name": "Price Fern", "price": 0, "quantity": 5, "categoryId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | price | Price must be greater than 0 |

  @BUG-004 @known-bug
  Scenario Outline: BUG-004 Page <page> of 12 plants with size 5 starts at the right record
    Given 12 plants named "Bulk" exist in "Ferns"
    When I send GET "/api/admin/plants?size=5&sortBy=name&sortDir=asc&page=<page>" as admin
    Then the response status is 200
    And the listed "name" values are "<plants>"

    Examples:
      | page | plants                                      |
      | 2    | Bulk 06, Bulk 07, Bulk 08, Bulk 09, Bulk 10 |
      | 3    | Bulk 11, Bulk 12                            |

  @BUG-006 @known-bug
  Scenario: BUG-006 A Client purchase reduces the stock
    Given these plants exist:
      | name       | category | price | quantity |
      | Stock Fern | Ferns    | 10.00 | 10       |
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:Stock Fern}, "quantity": 2 }
      """
    Then the response is 201 with the message "Purchase completed successfully."
    And the stock of "Stock Fern" is 8

  @BUG-006 @known-bug
  Scenario: BUG-006 Deleting a Client purchase returns the stock to its real value
    Given these plants exist:
      | name       | category | price | quantity |
      | Stock Fern | Ferns    | 10.00 | 10       |
    And these sales exist:
      | plant      | quantity | customer |
      | Stock Fern | 2        | user     |
    When I send DELETE "/api/admin/sales/{sale:Stock Fern}" as admin
    Then the response is 200 with the message "Sale deleted successfully"
    And the stock of "Stock Fern" is 10

  @BUG-006 @known-bug
  Scenario: BUG-006 A plant with stock 1 cannot be sold twice
    Given these plants exist:
      | name     | category | price | quantity |
      | One Fern | Ferns    | 10.00 | 1        |
    And these sales exist:
      | plant    | quantity | customer |
      | One Fern | 1        | user     |
    When I send POST "/api/client/purchases" as client with body:
      """
      { "plantId": {plant:One Fern}, "quantity": 1 }
      """
    Then the response is 409 with the message "This plant is out of stock"
