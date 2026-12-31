# B22 IT Group 07 – QA Automation Framework

## 1. Project Overview

This repository contains the **IS4600 – IT Quality Assurance** automated testing framework for the **QA Training Application**, built with **Cypress** and **Cucumber (BDD)** in JavaScript.

The framework is structured as a layered test automation architecture supporting both **UI testing** (via the Page Object Model) and **API testing** (via reusable API client classes). Currently, the framework includes a working **Admin Login** UI scenario and the folder structure for all target application modules.

- **Group:** B22 IT Group 07
- **Course:** IS4600 – IT Quality Assurance
- **Application Under Test:** QA Training Application
- **Automation Tool:** Cypress (`^16.7.0`)
- **BDD Framework:** `@badeball/cypress-cucumber-preprocessor` (`^28.0.1`)
- **Bundler:** `@bahmutov/cypress-esbuild-preprocessor` (`^2.2.8`)

## 2. Technologies Used

- **Node.js** & **npm**
- **JavaScript (ES6+)**
- **Cypress**
- **Cucumber (`@badeball/cypress-cucumber-preprocessor`)**
- **ESBuild (`@bahmutov/cypress-esbuild-preprocessor`)**

## 3. Prerequisites

Ensure the following are installed on your machine before running the framework:

- **Node.js** (LTS recommended) and **npm**
- **Google Chrome** (or another Cypress-supported browser)
- **QA Training Application** (running locally)

## 4. Installation Instructions

1. Clone the repository:

```bash
git clone https://github.com/Senthalan-SKS/B22_IT_Group_07.git
```

2. Navigate into the project directory:

```bash
cd B22_IT_Group_07
```

3. Install dependencies:

```bash
npm install
```

## 5. Running the QA Training Application

Before executing automated tests, start the **QA Training Application** locally and verify it is accessible at:

```text
http://localhost:8080
```

You can override the base URL or credentials without modifying tracked files using environment variables:

```bash
# Example (PowerShell)
$env:CYPRESS_BASE_URL="http://localhost:8080"
$env:CYPRESS_ADMIN_USERNAME="admin"
$env:CYPRESS_ADMIN_PASSWORD="your-password"
```

## 6. Opening Cypress (Interactive Mode)

Launch the Cypress Test Runner UI:

```bash
npm run cy:open
```

## 7. Running Tests in Headless Mode

Execute all `.feature` files in headless mode:

```bash
npm run cy:run
```

To run with a specific installed browser (e.g., Chrome):

```bash
npx cypress run --browser chrome
```

## 8. Project Folder Structure

```text
B22_IT_Group_07/
│
├── cypress/
│   ├── e2e/
│   │   ├── common/
│   │   │   ├── ui/
│   │   │   │   ├── features/
│   │   │   │   │   └── admin-login.feature
│   │   │   │   └── step_definitions/
│   │   │   │       └── admin-login.js
│   │   │   └── api/
│   │   │       ├── features/
│   │   │       └── step_definitions/
│   │   ├── category-management/
│   │   ├── plant-management/
│   │   ├── sales-management/
│   │   ├── user-management-dashboard/
│   │   └── plant-catalog/
│   │       └── (each module contains ui/{features,step_definitions} & api/{features,step_definitions})
│   │
│   ├── pages/
│   │   ├── common/
│   │   │   └── LoginPage.js
│   │   ├── category-management/
│   │   ├── plant-management/
│   │   ├── sales-management/
│   │   ├── user-management-dashboard/
│   │   └── plant-catalog/
│   │
│   ├── api/
│   │   ├── common/
│   │   │   └── ApiClient.js
│   │   ├── category-management/
│   │   ├── plant-management/
│   │   ├── sales-management/
│   │   ├── user-management-dashboard/
│   │   └── plant-catalog/
│   │
│   ├── fixtures/
│   │   ├── common/
│   │   ├── category-management/
│   │   ├── plant-management/
│   │   ├── sales-management/
│   │   ├── user-management-dashboard/
│   │   ├── plant-catalog/
│   │   └── example.json
│   │
│   └── support/
│       ├── commands.js
│       └── e2e.js
│
├── config/
│   └── testConfig.js
├── utils/
│   ├── testData.js
│   └── helpers.js
├── reports/
├── cypress.config.js
├── package.json
├── package-lock.json
├── README.md
└── .gitignore
```

## 9. Architectural Layers

The framework follows a 4-layer architecture:

1. **Tests (`cypress/e2e/`)**: Gherkin `.feature` files and Cucumber step definitions (`step_definitions/*.js`). All test assertions live in this layer.
2. **Page Objects & API Clients (`cypress/pages/`, `cypress/api/`)**: Encapsulate UI locators/interactions (`LoginPage.js`) and HTTP request wrappers (`ApiClient.js`) without embedding assertions.
3. **Configuration, Data & Utilities (`config/`, `cypress/fixtures/`, `utils/`)**: Centralised URLs, timeouts, and environment overrides (`config/testConfig.js`), test data helpers (`utils/testData.js`), and shared utilities (`utils/helpers.js`).
4. **Automation Tools (`cypress.config.js`, `cypress/support/`, `reports/`)**: Cypress runner, ESBuild + Cucumber preprocessor integration, failure screenshots, and report output directory.

> **Current implementation status:** `LoginPage.js`, `ApiClient.js`, `config/testConfig.js`, `utils/`, and the `admin-login.feature` UI test are implemented. Module-specific page objects (`category-management`, `plant-management`, `sales-management`, `user-management-dashboard`, `plant-catalog`) and API tests currently contain directory placeholders (`.gitkeep`) and will be implemented as module endpoints and selectors are confirmed.

## 10. Creating and Using Feature Files

Place `.feature` files inside the relevant module's `ui/features/` or `api/features/` folder:

```gherkin
Feature: Admin Login

  Scenario: Successful admin login
    Given I open the admin login page
    When I enter valid admin credentials
    And I click the login button
    Then I should see the admin dashboard
```

For data-driven tests, use Cucumber `Scenario Outline` with an `Examples:` table.

Cypress discovers all `.feature` files via `specPattern: "cypress/e2e/**/*.feature"` in `cypress.config.js` and discovers step definitions via `"stepDefinitions": "cypress/e2e/**/step_definitions/**/*.js"` in `package.json`.

## 11. Using Page Objects

Page objects live in `cypress/pages/<module>/`. Each page object encapsulates selectors and user actions:

```javascript
import LoginPage from "../../../../pages/common/LoginPage";

Given("I open the admin login page", () => {
  LoginPage.visit();
});
```

Keep assertions (`cy.url().should(...)`, `expect(...)`) inside step definitions, not inside page object methods.

## 12. Using API Clients

The base `ApiClient` in `cypress/api/common/ApiClient.js` wraps `cy.request()` and returns the Cypress response chain so assertions remain in step definitions:

```javascript
import ApiClient from "../../../../api/common/ApiClient";

When("I request the resource", () => {
  ApiClient.get("/api/example").as("apiResponse");
});

Then("the response status should be 200", () => {
  cy.get("@apiResponse").its("status").should("eq", 200);
});
```

Module-specific API clients (e.g., `CategoryApi.js`, `PlantApi.js`, `SalesApi.js`, `UserApi.js`, `PurchaseApi.js`) should be added under `cypress/api/<module>/` once their endpoints are verified.

## 13. Organising Test Data

- Store static JSON test data in `cypress/fixtures/<module>/` and load it with `cy.fixture("module/file.json")`.
- Use `utils/testData.js` for environment-aware data helpers.
- Use Cucumber `Scenario Outline` + `Examples` for data-driven scenarios.
- Never commit real passwords, API tokens, or `.env` files.

## 14. Git Branch and Pull Request Workflow

1. Create a feature branch from `main` for your assigned module or task (do not commit directly to `main`).
2. Keep each test independent and verify locally before pushing.
3. Open a Pull Request into `main` for peer review.
4. Generated artifacts (`cypress/screenshots/`, `cypress/videos/`, `reports/*` except `.gitkeep`) are excluded via `.gitignore`.
