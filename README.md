# B22 IT Group 07 – QA Automation Framework

## Project Overview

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

## Technologies Used

- Node.js
- npm
- JavaScript
- Cypress
- Cucumber
- ESBuild

## Prerequisites

Before running the tests, install:

- Node.js 22 or 24, and npm
- Google Chrome
- Java 21 and MySQL 8
- QA Training Application (Task 3 version)

## Installation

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

## Running the Application

The tests erase all data before every scenario, so they use their own database, `qa_training_app_auto`.
They refuse to run on a database whose name does not end in `_auto`. Your manual data in `qa_training_app` is safe.

Once: run `config/setup-database.sql` in MySQL Workbench as root.

Before testing: start the app on that database, in the folder that holds `qa-training-app.jar`:

```bash
java -jar qa-training-app.jar "--spring.datasource.url=jdbc:mysql://localhost:3306/qa_training_app_auto?serverTimezone=UTC"
```

Check that everything is ready, in the project folder:

```bash
npm run check:setup
```

If your laptop uses other values, set them in the terminal before running the tests. Command Prompt examples:

```bat
set CYPRESS_BASE_URL=http://localhost:8081
set DB_PORT=3307
set DB_PASSWORD=your-password
```

Do not commit real passwords or sensitive information to GitHub.

## Running Automated Tests

| What | Command |
|---|---|
| One test case | `npx cypress run --browser chrome --expose "tags=@UI_M02_005"` |
| One bug | `npx cypress run --browser chrome --expose "tags=@BUG-010"` |
| One member's tests | `npx cypress run --browser chrome --expose "tags=@225027B"` |
| All bug report tests | `npm run test:bugs` |
| Only tests that should pass | `npm run test:regression` |
| Everything | `npx cypress run --browser chrome` |
| Demo, slow and visible | `npx cypress run --browser chrome --headed --expose "tags=@UI_M02_005,pauseMs=1000"` |
| Cypress window | `npm run cy:open` |

The report is `reports/cucumber-report.html`. Screenshots of failures are in `cypress/screenshots`.

## Modules and Owners

| Module | Folder in `cypress/e2e` | Member | Test cases | Bugs |
|---|---|---|---|---|
| M1 Access control | `common` | 225008T | 35 | 019, 020 |
| M2 Categories | `category-management` | 225027B | 50 | 010 to 014 |
| M3 Plants | `plant-management` | 225104J | 60 | 003 to 007 |
| M4 Sales | `sales-management` | 225046G | 60 | 001, 002 |
| M5 Users and Dashboard | `user-management-dashboard` | 225065M | 31 | 008, 009 |
| M6 Client App | `plant-catalog` | 225009X | 55 | 015 to 018 |

Tags: `@known-bug` fails now because of a reported bug. `@needs-review` fails now and the group has to decide why.
Bug tests check the correct behaviour, so they fail until the bug is fixed.

Step definitions: a module sees its own steps and the steps in `common`. Put a step in `common` if more than one
module uses it. Never write the same step text twice.

## Project Structure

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
| `config/` | Test and database configuration |
| `utils/` | Shared helpers, test data, database reset |
| `reports/` | Test report output |

Each application module has separate folders to keep the test files organised.

## Framework Design

The framework uses reusable components to make test development and maintenance easier.

**Page Object Model (POM)**

Page objects are stored in `cypress/pages/`. They contain page selectors and reusable browser actions.

**API Client**

Reusable API request methods are stored in `cypress/api/`. They use Cypress `cy.request()` to communicate with application endpoints.

**Feature Files and Step Definitions**

Cucumber feature files describe test scenarios using Gherkin. Step definitions connect those scenarios to Cypress automation code.

**Test Data**

Reusable test data is stored in `cypress/fixtures/`. Shared configuration and helper functions are maintained separately.

## Git Workflow

All group members should follow these steps when working on their assigned modules:

1. Update the local `main` branch.
2. Create a separate feature branch for the assigned work.
3. Implement and test the assigned test cases.
4. Commit the changes with a meaningful commit message.
5. Push the feature branch to GitHub.
6. Create a Pull Request to merge the changes into `main`.

Avoid making direct commits to `main`.