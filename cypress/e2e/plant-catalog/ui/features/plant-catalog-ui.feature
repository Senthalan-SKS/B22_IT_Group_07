@m6 @ui @225009X
Feature: M6 Client App - UI
  Plant Catalog, Plant Details, Buy Plant and My Purchases (SRS 7.3 to 7.6)

  Background:
    Given the plant catalog test data exists

  @UI_M06_001
  Scenario: UI_M06_001 A Guest sees every detail of a plant in the catalog
    When I open "/client/plants"
    Then I am on the page "/client/plants"
    And "Peace Lily" in the "Catalog" list has:
      | Category | Indoor > Foliage |
      | Price    | 12.50            |
      | Stock    | In Stock         |
    And the Buy button of "Peace Lily" is enabled
    And "Aloe Vera" in the "Catalog" list has:
      | Category | Indoor > Succulent |
      | Price    | 5.00               |
      | Stock    | In Stock           |
    And the Buy button of "Aloe Vera" is enabled

  @UI_M06_002
  Scenario: UI_M06_002 The catalog shows 12 plants per page sorted by name
    When I open "/client/plants"
    Then the "Catalog" list shows only "Aloe Vera, Buy Test Plant, Concurrent Plant, Filler Plant 01, Filler Plant 02, Filler Plant 03, Filler Plant 04, Filler Plant 05, Jade Plant, Last Item Plant, Peace Lily, Rose Bush" in "Name"
    When I go to page 2 of the "Catalog" list
    Then the "Catalog" list shows only "Snake Plant, Stale Stock Plant" in "Name"

  @UI_M06_003
  Scenario: UI_M06_003 Search finds part of a name in any letter case
    When I open "/client/plants"
    And I search the "Catalog" list for "LIL"
    Then the "Catalog" list shows only "Peace Lily" in "Name"
    When I search the "Catalog" list for "aloe"
    Then the "Catalog" list shows only "Aloe Vera" in "Name"

  @UI_M06_004
  Scenario: UI_M06_004 A search with no match says so
    When I open "/client/plants"
    And I search the "Catalog" list for "zzzxyz"
    Then the "Catalog" list says "No plants found"

  @UI_M06_005
  Scenario: UI_M06_005 The category filter groups sub-categories under their main category
    When I open "/client/plants"
    Then the "Category" filter of the "Catalog" list offers:
      | main    | sub-categories     |
      | Indoor  | Foliage, Succulent |
      | Outdoor | Shrubs             |

  @UI_M06_006
  Scenario: UI_M06_006 A main category shows the plants of all its sub-categories
    When I open "/client/plants"
    And I filter the "Catalog" list by "Category" = "All Indoor"
    Then the "Catalog" list shows only "Aloe Vera, Buy Test Plant, Concurrent Plant, Jade Plant, Last Item Plant, Peace Lily, Snake Plant, Stale Stock Plant" in "Name"

  @UI_M06_007
  Scenario: UI_M06_007 A sub-category shows only its own plants
    When I open "/client/plants"
    And I filter the "Catalog" list by "Category" = "Succulent"
    Then the "Catalog" list shows only "Aloe Vera, Jade Plant, Stale Stock Plant" in "Name"

  @UI_M06_008
  Scenario: UI_M06_008 Plants can be sorted by price in both directions
    When I open "/client/plants"
    And I sort the "Catalog" list by "Price" ascending
    Then the "Catalog" list shows only "Filler Plant 01, Filler Plant 02, Filler Plant 03, Filler Plant 04, Filler Plant 05, Concurrent Plant, Aloe Vera, Stale Stock Plant, Jade Plant, Rose Bush, Last Item Plant, Peace Lily" in "Name"
    When I go to page 2 of the "Catalog" list
    Then the "Catalog" list shows only "Snake Plant, Buy Test Plant" in "Name"
    When I sort the "Catalog" list by "Price" descending
    Then the "Catalog" list starts with "Buy Test Plant, Snake Plant, Peace Lily" in "Name"
    And the numbers in "Price" of the "Catalog" list are sorted descending

  @UI_M06_009 @BUG-015 @known-bug
  Scenario: UI_M06_009 A plant without stock shows Out of Stock and cannot be bought
    When I open "/client/plants"
    Then "Rose Bush" has a red "Out of Stock" badge
    And the Buy button of "Rose Bush" is disabled
    And clicking Buy on "Rose Bush" does not leave the catalog

  @UI_M06_010
  Scenario: UI_M06_010 Stock from 1 to 4 shows the exact quantity
    When I open "/client/plants?page=2"
    Then "Snake Plant" has an orange "Only 4 left" badge
    And the Buy button of "Snake Plant" is enabled
    When I open "/client/plants"
    Then "Jade Plant" has an orange "Only 1 left" badge
    And the Buy button of "Jade Plant" is enabled

  @UI_M06_011
  Scenario: UI_M06_011 Stock of 5 or more shows In Stock without the quantity
    When I open "/client/plants"
    Then "Aloe Vera" has a green "In Stock" badge
    And the card of "Aloe Vera" does not show the number "5"
    And the Buy button of "Aloe Vera" is enabled
    And "Peace Lily" has a green "In Stock" badge
    And the card of "Peace Lily" does not show the number "20"
    And the Buy button of "Peace Lily" is enabled

  @UI_M06_012
  Scenario: UI_M06_012 A Guest who clicks Buy logs in and returns to the Buy Plant page
    When I open "/client/plants"
    And I click Buy on "Peace Lily"
    Then I am on the page "/client/login"
    When I log in with username "user" and password "User@123"
    Then I am on the page "/client/plants/{plant:Peace Lily}/buy"

  @UI_M06_013
  Scenario: UI_M06_013 Clicking a plant name opens its details
    When I open "/client/plants"
    And I click the plant name "Peace Lily"
    Then I am on the page "/client/plants/{plant:Peace Lily}"

  @UI_M06_014
  Scenario: UI_M06_014 The details page shows name, category, price, badge and Buy
    When I open "/client/plants/{plant:Peace Lily}"
    Then the details page shows "Peace Lily", "Indoor > Foliage", "12.50" and a green "In Stock" badge

  @UI_M06_015
  Scenario: UI_M06_015 Back to Catalog returns to the catalog
    When I open "/client/plants/{plant:Peace Lily}"
    And I click Back to Catalog
    Then I am on the page "/client/plants"

  @UI_M06_016
  Scenario: UI_M06_016 The details page of an unknown plant says so
    When I open "/client/plants/99999"
    Then the page shows "Plant not found"

  @UI_M06_017
  Scenario: UI_M06_017 The Buy Plant page shows the plant, exact stock and defaults
    Given I am logged in to the Client App as "user"
    When I open "/client/plants"
    And I click Buy on "Peace Lily"
    Then the Buy Plant page shows:
      | Plant           | Peace Lily |
      | Unit Price      | 12.50      |
      | Available Stock | 20         |
      | Quantity        | 1          |
      | Total Price     | 12.50      |

  @UI_M06_018 @BUG-012 @BUG-017 @known-bug
  Scenario: UI_M06_018 The Total Price follows the quantity
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I enter the quantity "3"
    Then the Total Price is "37.50"
    When I enter the quantity "7"
    Then the Total Price is "87.50"
    When I enter the quantity "20"
    Then the Total Price is "250.00"

  @UI_M06_019 @BUG-016 @known-bug
  Scenario: UI_M06_019 A Client buys a plant
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Buy Test Plant}/buy"
    And I enter the quantity "2"
    And I submit the "Buy Plant" form
    Then I am on the page "/client/purchases"
    And I see the success message "Purchase completed successfully."
    And "Buy Test Plant" in the "My Purchases" list has:
      | Quantity    | 2     |
      | Unit Price  | 20.00 |
      | Total Price | 40.00 |
    When I open "/client/plants"
    Then "Buy Test Plant" has a green "In Stock" badge
    And the stock of "Buy Test Plant" is 8

  @UI_M06_020 @BUG-016 @known-bug
  Scenario: UI_M06_020 A Client purchase is visible in the Admin App
    Given these sales exist:
      | plant          | quantity | customer |
      | Buy Test Plant | 2        | user     |
    When I open "/admin/login"
    And I log in with username "admin" and password "Admin@123"
    And I am on the page "/admin/dashboard"
    And I open "/admin/sales"
    And I search the "Sales" list for "Buy Test Plant"
    Then "Buy Test Plant" in the "Sales" list has:
      | Quantity    | 2     |
      | Total price | 40.00 |
      | Customer    | user  |
    And the sold date of "Buy Test Plant" is today
    When I open "/admin/plants"
    Then "Buy Test Plant" in the "Plants" list has:
      | Quantity | 8 |

  @UI_M06_021
  Scenario: UI_M06_021 A quantity above the stock is refused
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Snake Plant}/buy"
    And I enter the quantity "5"
    And I submit the "Buy Plant" form
    Then the "Buy Plant" form shows "Only 4 items available in stock" in red below "Quantity"
    And I am on the page "/client/plants/{plant:Snake Plant}/buy"
    And the client has 0 purchases
    When I open "/client/plants?page=2"
    Then "Snake Plant" has an orange "Only 4 left" badge

  @UI_M06_022 @BUG-016 @known-bug
  Scenario: UI_M06_022 A Client can buy the whole stock
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Last Item Plant}/buy"
    And I enter the quantity "1"
    And I submit the "Buy Plant" form
    Then I am on the page "/client/purchases"
    And I see the success message "Purchase completed successfully."
    When I open "/client/plants"
    Then "Last Item Plant" has a red "Out of Stock" badge
    And the Buy button of "Last Item Plant" is disabled

  @UI_M06_023
  Scenario: UI_M06_023 An empty quantity is refused
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I enter the quantity ""
    And I submit the "Buy Plant" form
    Then the "Buy Plant" form shows "Quantity is required" in red below "Quantity"
    And the client has 0 purchases

  @UI_M06_024 @BUG-018 @known-bug
  Scenario: UI_M06_024 A quantity of 0 is refused
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I enter the quantity "0"
    And I submit the "Buy Plant" form
    Then the client has 0 purchases
    And the stock of "Peace Lily" is 20
    And the "Buy Plant" form shows "Quantity must be greater than 0" in red below "Quantity"

  @UI_M06_025
  Scenario: UI_M06_025 A decimal quantity is refused
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I enter the quantity "1.5"
    And I submit the "Buy Plant" form
    Then the "Buy Plant" form shows "Quantity must be a whole number" in red below "Quantity"
    And the client has 0 purchases
    And the stock of "Peace Lily" is 20

  @UI_M06_026
  Scenario: UI_M06_026 The Buy Plant page of an out-of-stock plant says so
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Rose Bush}/buy"
    Then the Buy Plant page says the plant is out of stock
    And the Confirm Purchase button is disabled

  @UI_M06_027
  Scenario: UI_M06_027 The Buy Plant page of an unknown plant says so
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/99999/buy"
    Then the page shows "Plant not found"

  @UI_M06_028
  Scenario: UI_M06_028 Cancel returns to the details page without buying
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Peace Lily}/buy"
    And I cancel the "Buy Plant" form
    Then I am on the page "/client/plants/{plant:Peace Lily}"
    And the client has 0 purchases

  @UI_M06_029
  Scenario: UI_M06_029 A purchase is refused when the stock changed after the page loaded
    Given I am logged in to the Client App as "user"
    When I open "/client/plants/{plant:Stale Stock Plant}/buy"
    And the available stock on the Buy Plant page is "3"
    And I enter the quantity "3"
    And the Admin sells 2 of "Stale Stock Plant" in the meantime
    And I submit the "Buy Plant" form
    Then the "Buy Plant" form shows "Only 1 items available in stock" in red below "Quantity"
    And I am on the page "/client/plants/{plant:Stale Stock Plant}/buy"
    And the stock of "Stale Stock Plant" is 1
    And the client has 0 purchases
