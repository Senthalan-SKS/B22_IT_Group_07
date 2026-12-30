# Group 7 – QA Automation Framework

## Project Overview

This project contains automated test cases for the QA Training Application using **Cypress and Cucumber**.

The framework supports both **User Interface (UI) testing** and **API testing**, allowing the team to automate browser interactions and directly validate backend API endpoints.

**Group:** 7  
**Automation Tool:** Cypress  
**BDD Framework:** Cucumber  
**Programming Language:** JavaScript

## Technologies

- Node.js
- Cypress
- Cucumber
- ESBuild
- JavaScript

## Prerequisites

Install the following before running the tests:

- Node.js and npm
- Google Chrome
- QA Training Application

## Project Setup

### Step 1: Clone the repository

```bash
git clone https://github.com/Senthalan-SKS/B22_IT_Group_07.git
```

### Step 2: Navigate to the project directory

```bash
cd B22_IT_Group_07
```

### Step 3: Install dependencies

```bash
npm install
```

## Running the Tests

### Open Cypress Test Runner

```bash
npm run cy:open
```

### Run all automated tests in the terminal

```bash
npm run cy:run
```

## Project Structure

```text
cypress/
│
├── e2e/
│   │
│   ├── common/
│   │   ├── ui/
│   │   │   ├── features/
│   │   │   └── step_definitions/
│   │   │
│   │   └── api/
│   │       ├── features/
│   │       └── step_definitions/
│   │
│   ├── category-management/
│   │   ├── ui/
│   │   │   ├── features/
│   │   │   └── step_definitions/
│   │   └── api/
│   │       ├── features/
│   │       └── step_definitions/
│   │
│   ├── plant-management/
│   │   ├── ui/
│   │   │   ├── features/
│   │   │   └── step_definitions/
│   │   └── api/
│   │       ├── features/
│   │       └── step_definitions/
│   │
│   ├── sales-management/
│   │   ├── ui/
│   │   │   ├── features/
│   │   │   └── step_definitions/
│   │   └── api/
│   │       ├── features/
│   │       └── step_definitions/
│   │
│   ├── user-management-dashboard/
│   │   ├── ui/
│   │   │   ├── features/
│   │   │   └── step_definitions/
│   │   └── api/
│   │       ├── features/
│   │       └── step_definitions/
│   │
│   └── plant-catalog/
│       ├── ui/
│       │   ├── features/
│       │   └── step_definitions/
│       └── api/
│           ├── features/
│           └── step_definitions/
│
├── fixtures/
│
└── support/
    ├── commands.js
    └── e2e.js

cypress.config.js
package.json
package-lock.json
README.md
.gitignore
```

## UI Testing

The UI testing section contains browser-based automated tests, including:

- Login functionality
- Form validation
- Category management
- Searching and filtering
- User interface interactions

## API Testing

The API testing section is organized to support automated tests for backend endpoints, including:

- HTTP request validation
- Response status code verification
- Response body validation
- CRUD operations
- Invalid input and error handling

## Application Configuration

Before executing automated tests, ensure that the QA Training Application is running locally.

**Application URL:**

```text
http://localhost:8080
```

The application must be accessible from the local machine before running the relevant tests.

## Team Collaboration

- Each team member should work on a separate Git branch.
- Test cases should be committed and pushed to the relevant branch.
- Changes should be submitted through Pull Requests.
- Pull Requests should be reviewed before merging.
- The `main` branch will contain the integrated automation framework.

## Testing Framework

The project uses Cucumber's Given–When–Then structure to write readable test scenarios.

Cypress executes the automated tests, while Cucumber provides behaviour-driven test descriptions.

Both UI and API test scenarios are maintained separately within the same project, organized according to the assigned application modules.