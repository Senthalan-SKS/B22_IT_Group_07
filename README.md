# B22 IT Group 07 – QA Automation Framework

## 1. Project Overview

This project is developed for **IS4600 – IT Quality Assurance**.

It contains automated test cases for the QA Training Application using **Cypress, Cucumber, and JavaScript**.

The framework supports:
- UI testing
- API testing
- Behaviour-Driven Development (BDD)
- Reusable test components
- Test data management

**Group:** B22 IT Group 07  
**Application:** QA Training Application  
**Automation Tool:** Cypress  
**BDD Framework:** Cucumber  
**Programming Language:** JavaScript

## 2. Technologies Used

- Node.js
- npm
- JavaScript
- Cypress
- Cucumber
- ESBuild

## 3. Prerequisites

Before running the tests, install:

- Node.js and npm
- Google Chrome
- QA Training Application

## 4. Installation

Clone the repository:

```bash
git clone https://github.com/Senthalan-SKS/B22_IT_Group_07.git
```

Navigate to the project folder:

```bash
cd B22_IT_Group_07
```

Install the required dependencies:

```bash
npm install
```

## 5. Running the Application

Start the QA Training Application before running the automated tests.

Make sure the application is accessible at:

```text
http://localhost:8080
```

If your application uses a different URL, you can configure it using an environment variable.

For PowerShell:

```powershell
$env:CYPRESS_BASE_URL="http://localhost:8080"
```

Admin credentials can also be configured using environment variables:

```powershell
$env:CYPRESS_ADMIN_USERNAME="admin"
$env:CYPRESS_ADMIN_PASSWORD="your-password"
```

Do not commit real passwords or sensitive information to GitHub.

## 6. Running Automated Tests

### Open Cypress Test Runner

```bash
npm run cy:open
```

This opens the Cypress interface, where you can select and run feature files.

### Run Tests in Headless Mode

The following command runs the tests using Google Chrome:

```bash
npx cypress run --browser chrome
```

To run the default Cypress command:

```bash
npm run cy:run
```

## 7. Project Structure

```text
B22_IT_Group_07/
│
├── cypress/
│   ├── e2e/
│   │   ├── common/
│   │   ├── category-management/
│   │   ├── plant-management/
│   │   ├── sales-management/
│   │   ├── user-management-dashboard/
│   │   └── plant-catalog/
│   │
│   ├── pages/
│   │   ├── common/
│   │   ├── category-management/
│   │   ├── plant-management/
│   │   ├── sales-management/
│   │   ├── user-management-dashboard/
│   │   └── plant-catalog/
│   │
│   ├── api/
│   │   ├── common/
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
│   │   └── plant-catalog/
│   │
│   └── support/
│
├── config/
├── utils/
├── reports/
│
├── cypress.config.js
├── package.json
├── package-lock.json
├── README.md
└── .gitignore
```

### Folder Description

| Folder | Purpose |
|---|---|
| `e2e/` | Cucumber feature files and step definitions |
| `pages/` | Page Object Model classes for UI testing |
| `api/` | Reusable API client classes |
| `fixtures/` | JSON files containing test data |
| `support/` | Cypress support files and custom commands |
| `config/` | Test configuration |
| `utils/` | Shared helper functions |
| `reports/` | Test report output |

Each application module has separate folders to keep the test files organised.

## 8. Framework Design

The framework uses reusable components to make test development and maintenance easier.

**Page Object Model (POM)**

Page objects are stored in `cypress/pages/`. They contain page selectors and reusable browser actions.

**API Client**

Reusable API request methods are stored in `cypress/api/`. They use Cypress `cy.request()` to communicate with application endpoints.

**Feature Files and Step Definitions**

Cucumber feature files describe test scenarios using Gherkin. Step definitions connect those scenarios to Cypress automation code.

**Test Data**

Reusable test data is stored in `cypress/fixtures/`. Shared configuration and helper functions are maintained separately.

## 9. Git Workflow

All group members should follow these steps when working on their assigned modules:

1. Update the local `main` branch.
2. Create a separate feature branch for the assigned work.
3. Implement and test the assigned test cases.
4. Commit the changes with a meaningful commit message.
5. Push the feature branch to GitHub.
6. Create a Pull Request to merge the changes into `main`.

Avoid making direct commits to `main`.

## 10. Current Implementation Status

The initial automation framework has been configured.

Currently implemented:
- Cypress and Cucumber integration
- Common folder structure for all application modules
- Admin Login UI test scenario
- Login Page Object
- Reusable base API client
- Centralised configuration and utility files

Module-specific UI and API test cases will be added as development progresses.