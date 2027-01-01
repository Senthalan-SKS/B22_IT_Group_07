@m3 @ui @225104J
Feature: M3 Plant management - UI
  List, search, filter, sort, add, edit and delete plants (SRS 6.4)

  Background:
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Ferns  | Indoor |
      | Palms  | Indoor |

  @UI_M03_001
  Scenario: UI_M03_001 The list shows the required columns, default sort and price format
    Given 12 plants named "Plant" exist in "Ferns"
    And I am logged in to the Admin App
    When I open "/admin/plants"
    Then the "Plants" list has the columns "Name, Category, Price, Quantity, Actions"
    And the "Plants" list shows 10 rows
    And the "Name" column of the "Plants" list is sorted ascending
    And every "Price" in the "Plants" list has two decimal places
    And the Add Plant button is shown
    And the "Edit" action is available for "Plant 01" in the "Plants" list
    And the "Delete" action is available for "Plant 01" in the "Plants" list

  @UI_M03_002
  Scenario: UI_M03_002 Search finds part of a name in any letter case
    Given these plants exist:
      | name     | category | price | quantity |
      | Aloe QA3 | Ferns    | 15.50 | 20       |
      | Fern QA3 | Ferns    | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I search the "Plants" list for "aLOe"
    Then the "Plants" list shows only "Aloe QA3" in "Name"

  @UI_M03_003
  Scenario: UI_M03_003 A search with no match says so
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I search the "Plants" list for "zzzzqq"
    Then the "Plants" list says "No plants found"

  @UI_M03_004
  Scenario: UI_M03_004 Filtering by a main category shows the plants of its sub-categories
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
      | Palm QA3 | Palms    | 9.00  | 5        |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I filter the "Plants" list by "Category" = "All Indoor"
    Then the "Plants" list shows only "Fern QA3, Palm QA3" in "Name"

  @UI_M03_005
  Scenario: UI_M03_005 Filtering by a sub-category shows only its plants
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
      | Palm QA3 | Palms    | 9.00  | 5        |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I filter the "Plants" list by "Category" = "Ferns"
    Then the "Plants" list shows only "Fern QA3" in "Name"

  @UI_M03_006
  Scenario: UI_M03_006 Plants can be sorted by Price descending
    Given these plants exist:
      | name    | category | price | quantity |
      | Plant A | Ferns    | 20.00 | 7        |
      | Plant B | Ferns    | 150.00 | 30       |
      | Plant C | Ferns    | 20.00 | 0        |
      | Plant D | Ferns    | 3.50  | 12       |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I sort the "Plants" list by "Price" descending
    Then the "Plants" list shows only "Plant B, Plant A, Plant C, Plant D" in "Name"

  @UI_M03_007
  Scenario: UI_M03_007 Plants can be sorted by Quantity ascending
    Given these plants exist:
      | name    | category | price | quantity |
      | Plant A | Ferns    | 20.00 | 7        |
      | Plant B | Ferns    | 150.00 | 30       |
      | Plant C | Ferns    | 20.00 | 0        |
      | Plant D | Ferns    | 3.50  | 12       |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I sort the "Plants" list by "Quantity" ascending
    Then the "Plants" list shows only "Plant C, Plant A, Plant D, Plant B" in "Name"

  @UI_M03_008 @BUG-005 @known-bug
  Scenario: UI_M03_008 The Low badge is shown only below 5
    Given these plants exist:
      | name     | category | price | quantity |
      | Qty Zero | Ferns    | 10.00 | 0        |
      | Qty Four | Ferns    | 10.00 | 4        |
      | Qty Five | Ferns    | 10.00 | 5        |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    Then the Low badge is shown for "Qty Zero"
    And the Low badge is shown for "Qty Four"
    And no Low badge is shown for "Qty Five"

  @UI_M03_009 @BUG-004 @known-bug
  Scenario: UI_M03_009 Page 1 has 10 plants and page 2 has the rest
    Given 12 plants named "Plant" exist in "Ferns"
    And I am logged in to the Admin App
    When I open "/admin/plants"
    Then the "Plants" list shows 10 rows
    When I go to page 2 of the "Plants" list
    Then the "Plants" list shows only "Plant 11, Plant 12" in "Name"

  @UI_M03_010
  Scenario: UI_M03_010 Add Plant opens the form and offers only sub-categories
    Given I am logged in to the Admin App
    When I open "/admin/plants"
    And I click Add Plant
    Then I am on the page "/admin/plants/add"
    And the "Category" list in the "Plant" form offers only "Ferns, Palms"

  @UI_M03_011
  Scenario: UI_M03_011 A plant with valid data is added
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Fern QA3 |
      | Category | Ferns |
      | Price    | 12.5 |
      | Quantity | 10 |
    And I submit the "Plant" form
    Then I am on the page "/admin/plants"
    And I see the success message "Plant created successfully"
    And "Fern QA3" in the "Plants" list has:
      | Price    | 12.50 |
      | Quantity | 10 |

  @UI_M03_012
  Scenario: UI_M03_012 Every required field shows its message
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I submit the "Plant" form
    Then the "Plant" form shows these errors in red:
      | Name     | Plant name is required |
      | Category | Category is required   |
      | Price    | Price is required      |
      | Quantity | Quantity is required   |
    And I am on the page "/admin/plants/add"

  @UI_M03_013
  Scenario: UI_M03_013 A name with 2 characters is refused
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Ab |
      | Category | Ferns |
      | Price    | 10 |
      | Quantity | 5 |
    And I submit the "Plant" form
    Then the "Plant" form shows "Plant name must be between 3 and 25 characters" in red below "Name"

  @UI_M03_014
  Scenario: UI_M03_014 A name with 26 characters is refused
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | ABCDEFGHIJKLMNOPQRSTUVWXYZ |
      | Category | Ferns |
      | Price    | 10 |
      | Quantity | 5 |
    And I submit the "Plant" form
    Then the "Plant" form shows "Plant name must be between 3 and 25 characters" in red below "Name"

  @UI_M03_015
  Scenario: UI_M03_015 A name that exists in another letter case is refused
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | FERN qa3 |
      | Category | Ferns |
      | Price    | 10 |
      | Quantity | 5 |
    And I submit the "Plant" form
    Then the "Plant" form shows "Plant name already exists" in red below "Name"
    And I am on the page "/admin/plants/add"

  @UI_M03_016
  Scenario: UI_M03_016 Spaces before and after the name are removed
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | ␣␣Palm QA3␣␣ |
      | Category | Palms |
      | Price    | 9 |
      | Quantity | 5 |
    And I submit the "Plant" form
    Then I am on the page "/admin/plants"
    And I see the success message "Plant created successfully"
    And the "Plants" list shows only "Palm QA3" in "Name"

  @UI_M03_017
  Scenario: UI_M03_017 A price above 10000.00 is refused
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Gold Plant |
      | Category | Ferns |
      | Price    | 10000.01 |
      | Quantity | 1 |
    And I submit the "Plant" form
    Then the "Plant" form shows "Price cannot exceed 10000.00" in red below "Price"

  @UI_M03_018
  Scenario: UI_M03_018 A price of exactly 10000.00 is accepted
    # The app shows thousands with a comma: 10,000.00
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Gold Plant 2 |
      | Category | Ferns |
      | Price    | 10000.00 |
      | Quantity | 1 |
    And I submit the "Plant" form
    Then I am on the page "/admin/plants"
    And I see the success message "Plant created successfully"
    And "Gold Plant 2" in the "Plants" list has:
      | Price    | 10,000.00 |
      | Quantity | 1 |

  @UI_M03_019 @BUG-003 @known-bug
  Scenario: UI_M03_019 Wrong prices show the right message
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Price Test |
      | Category | Ferns |
      | Price    | (empty) |
      | Quantity | 5 |
    Then submitting these "Price" values in the "Plant" form shows:
      | value  | message                                 |
      | 10.555 | Price can have at most 2 decimal places |
      | 0      | Price must be greater than 0            |
      | abc    | Price must be a number                  |

  @UI_M03_020
  Scenario: UI_M03_020 A price of 10.500 is saved as 10.50
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Trail QA3 |
      | Category | Ferns |
      | Price    | 10.500 |
      | Quantity | 3 |
    And I submit the "Plant" form
    Then I am on the page "/admin/plants"
    And I see the success message "Plant created successfully"
    And "Trail QA3" in the "Plants" list has:
      | Price    | 10.50 |
      | Quantity | 3 |

  @UI_M03_021
  Scenario: UI_M03_021 Wrong quantities show the right message
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name     | Qty Test |
      | Category | Ferns |
      | Price    | 10 |
      | Quantity | (empty) |
    Then submitting these "Quantity" values in the "Plant" form shows:
      | value | message                       |
      | -1    | Quantity cannot be negative   |
      | 2.5   | Quantity must be a whole number |

  @UI_M03_022
  Scenario: UI_M03_022 Cancel returns to the list without saving
    Given I am logged in to the Admin App
    When I open "/admin/plants/add"
    And I fill in the "Plant" form:
      | Name | Temp Plant |
    And I cancel the "Plant" form
    Then I am on the page "/admin/plants"
    And the "Plants" list says "No plants found"

  @UI_M03_023
  Scenario: UI_M03_023 A plant can be edited
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
    And I am logged in to the Admin App
    When I open "/admin/plants/edit/{plant:Fern QA3}"
    And I fill in the "Plant" form:
      | Price    | 14.00 |
      | Quantity | 25    |
    And I submit the "Plant" form
    Then I am on the page "/admin/plants"
    And I see the success message "Plant updated successfully"
    And "Fern QA3" in the "Plants" list has:
      | Price    | 14.00 |
      | Quantity | 25 |

  @UI_M03_024
  Scenario: UI_M03_024 The Edit page of an unknown plant says so
    Given I am logged in to the Admin App
    When I open "/admin/plants/edit/999999"
    Then the page shows "Plant not found"

  @UI_M03_025
  Scenario: UI_M03_025 A plant is deleted only after the prompt is confirmed
    Given these plants exist:
      | name       | category | price | quantity |
      | Temp Plant | Ferns    | 10.00 | 5        |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I click "Delete" for "Temp Plant" in the "Plants" list
    And I cancel the prompt
    Then the "Plants" list shows "Temp Plant"
    When I click "Delete" for "Temp Plant" in the "Plants" list
    And I confirm the prompt
    Then I see the success message "Plant deleted successfully"
    And the "Plants" list says "No plants found"

  @UI_M03_026
  Scenario: UI_M03_026 A plant with sales cannot be deleted
    Given these plants exist:
      | name     | category | price | quantity |
      | Fern QA3 | Ferns    | 12.50 | 10       |
    And these sales exist:
      | plant    | quantity | customer |
      | Fern QA3 | 1        | Admin    |
    And I am logged in to the Admin App
    When I open "/admin/plants"
    And I click "Delete" for "Fern QA3" in the "Plants" list
    And I confirm the prompt
    Then I see the error message "Plant cannot be deleted because it has sales records."
    And the "Plants" list shows "Fern QA3"

  @UI_M03_027
  Scenario: UI_M03_027 A Client session cannot open Plant Management
    Given I am logged in to the Client App as "user"
    When I open "/admin/plants"
    Then I am on the page "/admin/login"
