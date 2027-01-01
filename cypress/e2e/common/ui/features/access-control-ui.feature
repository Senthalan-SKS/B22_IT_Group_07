@m1 @ui @225008T
Feature: M1 Access control - UI
  Visitors see only the pages their role allows (SRS 3.2, 3.3, 3.4, 5.1, 8)

  Scenario Outline: <id> A visitor who is not logged in is sent to the Admin login page from <page>
    When I open "<path>"
    Then I am on the page "/admin/login"

    @UI_M01_001
    Examples:
      | id         | page | path |
      | UI_M01_001 | the Dashboard | /admin/dashboard |

    @UI_M01_002
    Examples:
      | id         | page | path |
      | UI_M01_002 | Category Management | /admin/categories |

    @UI_M01_003
    Examples:
      | id         | page | path |
      | UI_M01_003 | Plant Management | /admin/plants |

    @UI_M01_004
    Examples:
      | id         | page | path |
      | UI_M01_004 | Sales Management | /admin/sales |

    @UI_M01_005
    Examples:
      | id         | page | path |
      | UI_M01_005 | User Management | /admin/users |

    @UI_M01_006
    Examples:
      | id         | page | path |
      | UI_M01_006 | the Add Category page | /admin/categories/add |

    @UI_M01_007
    Examples:
      | id         | page | path |
      | UI_M01_007 | the Sell Plant page | /admin/sales/new |

  @UI_M01_008
  Scenario: UI_M01_008 A Guest is sent to the Client login page from My Purchases
    When I open "/client/purchases"
    Then I am on the page "/client/login"

  @UI_M01_009
  Scenario: UI_M01_009 A Guest is sent to the Client login page from the Buy Plant page
    Given these categories exist:
      | name    | parent |
      | Indoor  |        |
      | Foliage | Indoor |
    And these plants exist:
      | name        | category | price | quantity |
      | Snake Plant | Foliage  | 15.00 | 4        |
    When I open "/client/plants/{plant:Snake Plant}/buy"
    Then I am on the page "/client/login"

  @UI_M01_010
  Scenario: UI_M01_010 The success message is shown when an Admin logs out
    Given I am logged in to the Admin App
    When I open "/admin/dashboard"
    And I log out of the Admin App
    Then I see the success message "You have been logged out successfully."

  @UI_M01_011
  Scenario: UI_M01_011 An Admin goes to the Admin login page after logout
    Given I am logged in to the Admin App
    When I open "/admin/dashboard"
    And I log out of the Admin App
    Then I am on the page "/admin/login"

  @UI_M01_012
  Scenario: UI_M01_012 The success message is shown when a Client logs out
    Given I am logged in to the Client App as "user"
    When I open "/client/plants"
    And I log out of the Client App
    Then I see the success message "You have been logged out successfully."

  @UI_M01_013
  Scenario: UI_M01_013 A Client goes to the Plant Catalog after logout
    Given I am logged in to the Client App as "user"
    When I open "/client/plants"
    And I log out of the Client App
    Then I see the success message "You have been logged out successfully."
    And I am on the page "/client/plants"

  @UI_M01_014
  Scenario: UI_M01_014 The Dashboard cannot be opened after logout
    Given I am logged in to the Admin App
    When I open "/admin/dashboard"
    And I log out of the Admin App
    And I see the success message "You have been logged out successfully."
    And I open "/admin/dashboard"
    Then I am on the page "/admin/login"

  @UI_M01_015
  Scenario: UI_M01_015 A Client session does not open Admin pages
    Given I am logged in to the Client App as "user"
    When I open "/admin/dashboard"
    Then I am on the page "/admin/login"

  @UI_M01_016
  Scenario: UI_M01_016 An Admin session does not open Client-only pages
    Given I am logged in to the Admin App
    When I open "/client/purchases"
    Then I am on the page "/client/login"
