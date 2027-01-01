@m2 @ui @225027B
Feature: M2 Category management - UI
  List, search, filter, sort, add, edit and delete categories (SRS 6.3)

  Background:
    Given I am logged in to the Admin App

  @UI_M02_001
  Scenario: UI_M02_001 Filtering by parent shows only its sub-categories
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
      | Herbs   | Indoor  |
      | Roses   | Outdoor |
    When I open "/admin/categories"
    And I filter the "Categories" list by "Parent category" = "Indoor"
    Then the "Categories" list shows only "Ferns, Herbs" in "Name"

  @UI_M02_002
  Scenario: UI_M02_002 A category that is not in use can be deleted
    Given these categories exist:
      | name  | parent  |
      | Cacti |         |
    When I open "/admin/categories"
    And I click "Delete" for "Cacti" in the "Categories" list
    And I confirm the prompt
    Then I see the success message "Category deleted successfully"
    And the "Categories" list says "No category found"

  @UI_M02_003
  Scenario: UI_M02_003 A category with 1 sub-category cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    When I open "/admin/categories"
    And I click "Delete" for "Indoor" in the "Categories" list
    And I confirm the prompt
    Then I see the error message "Category cannot be deleted because it has 1 sub-category."
    And the "Categories" list shows "Indoor"

  @UI_M02_004
  Scenario: UI_M02_004 A sub-category with 2 plants cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    And these plants exist:
      | name            | category | price | quantity |
      | Boston Fern     | Ferns    | 10.00 | 5        |
      | Maidenhair Fern | Ferns    | 12.00 | 5        |
    When I open "/admin/categories"
    And I click "Delete" for "Ferns" in the "Categories" list
    And I confirm the prompt
    Then I see the error message "Category cannot be deleted because it has 2 plants."
    And the "Categories" list shows "Ferns"

  @UI_M02_005
  Scenario: UI_M02_005 A main category can be created without a parent
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Indoor |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category created successfully"
    And "Indoor" in the "Categories" list has:
      | Parent | — |

  @UI_M02_006
  Scenario: UI_M02_006 A sub-category can be created under a main category
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Ferns |
      | Parent Category | Indoor |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category created successfully"
    And "Ferns" in the "Categories" list has:
      | Parent | Indoor |

  @UI_M02_007
  Scenario: UI_M02_007 An empty name is refused
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | (empty) |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then the "Category" form shows "Category name is required" in red below "Category Name"

  @UI_M02_008
  Scenario: UI_M02_008 A name with 11 characters is refused
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Houseplants |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then the "Category" form shows "Category name must be between 3 and 10 characters" in red below "Category Name"

  @UI_M02_009
  Scenario: UI_M02_009 A name that exists in another letter case is refused
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | INDOOR |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then the "Category" form shows "Category name already exists" in red below "Category Name"

  @UI_M02_010
  Scenario: UI_M02_010 A main category with sub-categories cannot be moved under another category
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
    When I open "/admin/categories"
    And I click "Edit" for "Indoor" in the "Categories" list
    And I fill in the "Category" form:
      | Parent Category | Outdoor |
    And I submit the "Category" form
    Then the "Category" form shows "A category with sub-categories cannot be moved under another category" in red below "Parent Category"

  @UI_M02_011
  Scenario: UI_M02_011 The same name can be used under a different parent
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Ferns |
      | Parent Category | Outdoor |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category created successfully"

  @UI_M02_012
  Scenario: UI_M02_012 A sub-category with plants cannot become a main category
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    And these plants exist:
      | name        | category | price | quantity |
      | Boston Fern | Ferns    | 10.00 | 5        |
    When I open "/admin/categories"
    And I click "Edit" for "Ferns" in the "Categories" list
    And I fill in the "Category" form:
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then the "Category" form shows "A category with plants must stay a sub-category" in red below "Parent Category"

  @UI_M02_013
  Scenario: UI_M02_013 A category can be renamed
    Given these categories exist:
      | name  | parent  |
      | Cacti |         |
    When I open "/admin/categories"
    And I click "Edit" for "Cacti" in the "Categories" list
    And I fill in the "Category" form:
      | Category Name | Cactus |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category updated successfully"
    And the "Categories" list shows only "Cactus" in "Name"

  @UI_M02_014
  Scenario: UI_M02_014 A name with 2 characters is refused
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Ab |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then the "Category" form shows "Category name must be between 3 and 10 characters" in red below "Category Name"

  @UI_M02_015
  Scenario: UI_M02_015 A name with exactly 3 characters is accepted
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Fig |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category created successfully"
    And the "Categories" list shows "Fig"

  @UI_M02_016
  Scenario: UI_M02_016 The Parent Category list offers only main categories
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
    When I open "/admin/categories/add"
    Then the "Parent Category" list in the "Category" form offers only "Indoor, Outdoor"

  @UI_M02_017
  Scenario: UI_M02_017 A category is not offered as its own parent
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
    When I open "/admin/categories"
    And I click "Edit" for "Outdoor" in the "Categories" list
    Then the "Parent Category" list in the "Category" form offers only "Indoor"

  @UI_M02_018
  Scenario: UI_M02_018 Spaces before and after the name are removed
    # ␣ stands for one space, because Gherkin tables drop leading and trailing spaces.
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | ␣␣Herbs␣␣ |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category created successfully"
    And the "Categories" list shows only "Herbs" in "Name"

  @UI_M02_019
  Scenario: UI_M02_019 Main categories come last when sorting by Parent descending
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Ferns   | Indoor  |
    When I open "/admin/categories"
    And I sort the "Categories" list by "Parent" descending
    Then the "Categories" list shows only "Ferns, Indoor, Outdoor" in "Name"

  @UI_M02_020
  Scenario: UI_M02_020 Renaming to a name that exists under the same parent is refused
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
      | Herbs  | Indoor  |
    When I open "/admin/categories"
    And I click "Edit" for "Herbs" in the "Categories" list
    And I fill in the "Category" form:
      | Category Name | ferns |
    And I submit the "Category" form
    Then the "Category" form shows "Category name already exists" in red below "Category Name"

  @UI_M02_021
  Scenario: UI_M02_021 Search finds part of a name in any letter case
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Herbs   |         |
    When I open "/admin/categories"
    And I search the "Categories" list for "iNd"
    Then the "Categories" list shows only "Indoor" in "Name"

  @UI_M02_022
  Scenario: UI_M02_022 A name with exactly 10 characters is accepted
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | Greenhouse |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then I am on the page "/admin/categories"
    And I see the success message "Category created successfully"
    And the "Categories" list shows "Greenhouse"

  @UI_M02_023
  Scenario: UI_M02_023 A category with 2 sub-categories cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
      | Herbs  | Indoor  |
    When I open "/admin/categories"
    And I click "Delete" for "Indoor" in the "Categories" list
    And I confirm the prompt
    Then I see the error message "Category cannot be deleted because it has 2 sub-categories."
    And the "Categories" list shows "Indoor"

  @UI_M02_024
  Scenario: UI_M02_024 A sub-category with 1 plant cannot be deleted
    Given these categories exist:
      | name   | parent  |
      | Indoor |         |
      | Ferns  | Indoor  |
    And these plants exist:
      | name        | category | price | quantity |
      | Boston Fern | Ferns    | 10.00 | 5        |
    When I open "/admin/categories"
    And I click "Delete" for "Ferns" in the "Categories" list
    And I confirm the prompt
    Then I see the error message "Category cannot be deleted because it has 1 plant."
    And the "Categories" list shows "Ferns"

  @UI_M02_025
  Scenario: UI_M02_025 A name with only spaces is refused
    When I open "/admin/categories/add"
    And I fill in the "Category" form:
      | Category Name   | ␣␣␣ |
      | Parent Category | (empty) |
    And I submit the "Category" form
    Then the "Category" form shows "Category name is required" in red below "Category Name"
