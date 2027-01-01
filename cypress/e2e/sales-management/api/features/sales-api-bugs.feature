@m4 @api @bug-report @225046G
Feature: M4 Bug report tests (API) - reported by 225046G
  Each scenario checks the CORRECT behaviour, so it fails until the bug is fixed.

  @BUG-002 @known-bug
  Scenario Outline: BUG-002 Sales can be filtered with 29 February of a leap year: <query>
    When I send GET "/api/admin/sales?<query>" as admin
    Then the response is 200 with the message "Sales retrieved successfully"

    Examples:
      | query                                  |
      | soldFrom=2024-02-29&soldTo=2028-02-24  |
      | soldFrom=2024-02-01&soldTo=2028-02-29  |
