@m2 @api @225027B
Feature: M2 Category management - API
  The same category rules, checked through the API (SRS 4.5 to 4.8, 6.3)

  @API_M02_001
  Scenario: API_M02_001 A main category is created
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Indoor", "parentId": null }
      """
    Then the response is 201 with the message "Category created successfully"
    And the response data includes:
      """
      { "id": 1, "name": "Indoor", "parentId": null }
      """

  @API_M02_002
  Scenario: API_M02_002 A sub-category is created
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Ferns", "parentId": {category:Indoor} }
      """
    Then the response is 201 with the message "Category created successfully"
    And the response data includes:
      """
      { "id": 2, "name": "Ferns", "parentId": 1 }
      """

  @API_M02_003
  Scenario: API_M02_003 A name with 11 characters is refused
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Houseplants", "parentId": null }
      """
    Then the request is refused with these field errors:
      | name | Category name must be between 3 and 10 characters |

  @API_M02_004
  Scenario: API_M02_004 A parent that is a sub-category is refused
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Maiden", "parentId": {category:Ferns} }
      """
    Then the request is refused with these field errors:
      | parentId | Parent category must be a main category |

  @API_M02_005
  Scenario: API_M02_005 Categories can be filtered by parent
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
      | Herbs   | Indoor  |
      | Roses   | Outdoor |
    When I send GET "/api/admin/categories?parentId={category:Indoor}" as admin
    Then the response status is 200
    And the response data includes:
      """
      { "content": [
        { "name": "Ferns", "parentId": 1, "parentName": "Indoor" },
        { "name": "Herbs", "parentId": 1, "parentName": "Indoor" }
      ] }
      """

  @API_M02_006
  Scenario: API_M02_006 One category can be read by its ID
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
    When I send GET "/api/admin/categories/{category:Indoor}" as admin
    Then the response status is 200
    And the response data includes:
      """
      { "id": 1, "name": "Indoor", "parentId": null }
      """

  @API_M02_007
  Scenario: API_M02_007 The Parent Category endpoint lists only main categories
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Ferns   | Indoor  |
      | Outdoor |         |
    When I send GET "/api/admin/categories/main" as admin
    Then the response status is 200
    And the listed "name" values are "Indoor, Outdoor"

  @API_M02_008
  Scenario: API_M02_008 The Plant Category endpoint lists only sub-categories
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Ferns   | Indoor  |
      | Outdoor |         |
    When I send GET "/api/admin/categories/sub" as admin
    Then the response status is 200
    And the listed "name" values are "Ferns"

  @API_M02_009
  Scenario: API_M02_009 A category cannot be its own parent
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
    When I send PUT "/api/admin/categories/{category:Indoor}" as admin with body:
      """
      { "name": "Indoor", "parentId": {category:Indoor} }
      """
    Then the request is refused with these field errors:
      | parentId | A category cannot be its own parent |

  @API_M02_010
  Scenario: API_M02_010 A category with 1 sub-category cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    When I send DELETE "/api/admin/categories/{category:Indoor}" as admin
    Then the response is 409 with the message "Category cannot be deleted because it has 1 sub-category."

  @API_M02_011
  Scenario: API_M02_011 A category that is not in use can be deleted
    Given these categories exist:
      | name  | parent  |
      | Cacti |         |
    When I send DELETE "/api/admin/categories/{category:Cacti}" as admin
    Then the response is 200 with the message "Category deleted successfully"

  @API_M02_012
  Scenario: API_M02_012 A main category with sub-categories cannot be moved
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
    When I send PUT "/api/admin/categories/{category:Indoor}" as admin with body:
      """
      { "name": "Indoor", "parentId": {category:Outdoor} }
      """
    Then the request is refused with these field errors:
      | parentId | A category with sub-categories cannot be moved under another category |

  @API_M02_013
  Scenario: API_M02_013 A sub-category with plants cannot become a main category
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    And these plants exist:
      | name        | category | price | quantity |
      | Boston Fern | Ferns    | 10.00 | 5        |
    When I send PUT "/api/admin/categories/{category:Ferns}" as admin with body:
      """
      { "name": "Ferns", "parentId": null }
      """
    Then the request is refused with these field errors:
      | parentId | A category with plants must stay a sub-category |

  @API_M02_014
  Scenario: API_M02_014 A name with 2 characters is refused
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Ab", "parentId": null }
      """
    Then the request is refused with these field errors:
      | name | Category name must be between 3 and 10 characters |

  @API_M02_015
  Scenario: API_M02_015 A name with exactly 3 characters is accepted
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Fig", "parentId": null }
      """
    Then the response is 201 with the message "Category created successfully"
    And the response data includes:
      """
      { "id": 1, "name": "Fig", "parentId": null }
      """

  @API_M02_016
  Scenario: API_M02_016 An empty name is refused
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "", "parentId": null }
      """
    Then the request is refused with these field errors:
      | name | Category name is required |

  @API_M02_017
  Scenario: API_M02_017 Spaces before and after the name are removed
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "  Herbs  ", "parentId": null }
      """
    Then the response is 201 with the message "Category created successfully"
    And the response data includes:
      """
      { "id": 1, "name": "Herbs", "parentId": null }
      """

  @API_M02_018
  Scenario: API_M02_018 A name that exists in another letter case is refused
    # Corrected: the Task 01 sheet expects the text in "message". The API returns it under errors (SRS 4.5).
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "INDOOR", "parentId": null }
      """
    Then the request is refused with status 409 and these field errors:
      | name | Category name already exists |

  @API_M02_019
  Scenario: API_M02_019 A category can be renamed
    Given these categories exist:
      | name  | parent  |
      | Cacti |         |
    When I send PUT "/api/admin/categories/{category:Cacti}" as admin with body:
      """
      { "name": "Cactus", "parentId": null }
      """
    Then the response is 200 with the message "Category updated successfully"
    And the response data includes:
      """
      { "id": 1, "name": "Cactus", "parentId": null }
      """

  @API_M02_020
  Scenario: API_M02_020 Renaming to a name that exists under the same parent is refused
    # Corrected: the Task 01 sheet expects the text in "message". The API returns it under errors (SRS 4.5).
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
      | Herbs  | Indoor  |
    When I send PUT "/api/admin/categories/{category:Herbs}" as admin with body:
      """
      { "name": "ferns", "parentId": {category:Indoor} }
      """
    Then the request is refused with status 409 and these field errors:
      | name | Category name already exists |

  @API_M02_021
  Scenario: API_M02_021 A sub-category with 2 plants cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    And these plants exist:
      | name            | category | price | quantity |
      | Boston Fern     | Ferns    | 10.00 | 5        |
      | Maidenhair Fern | Ferns    | 12.00 | 5        |
    When I send DELETE "/api/admin/categories/{category:Ferns}" as admin
    Then the response is 409 with the message "Category cannot be deleted because it has 2 plants."

  @API_M02_022
  Scenario: API_M02_022 A name with exactly 10 characters is accepted
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "Greenhouse", "parentId": null }
      """
    Then the response is 201 with the message "Category created successfully"
    And the response data includes:
      """
      { "id": 1, "name": "Greenhouse", "parentId": null }
      """

  @API_M02_023
  Scenario: API_M02_023 A category with 2 sub-categories cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
      | Herbs  | Indoor  |
    When I send DELETE "/api/admin/categories/{category:Indoor}" as admin
    Then the response is 409 with the message "Category cannot be deleted because it has 2 sub-categories."

  @API_M02_024
  Scenario: API_M02_024 A sub-category with 1 plant cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    And these plants exist:
      | name        | category | price | quantity |
      | Boston Fern | Ferns    | 10.00 | 5        |
    When I send DELETE "/api/admin/categories/{category:Ferns}" as admin
    Then the response is 409 with the message "Category cannot be deleted because it has 1 plant."

  @API_M02_025
  Scenario: API_M02_025 A name with only spaces is refused
    When I send POST "/api/admin/categories" as admin with body:
      """
      { "name": "   ", "parentId": null }
      """
    Then the request is refused with these field errors:
      | name | Category name is required |
