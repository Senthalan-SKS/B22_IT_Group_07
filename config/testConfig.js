/**
 * Centralised test configuration for the QA Training Application.
 * Compatible with both Node (cypress.config.js) and Cypress browser specs.
 */
const getEnvVar = (name, defaultValue) => {
  if (typeof Cypress !== "undefined" && typeof Cypress.expose === "function") {
    const cypressVal = Cypress.expose(name);
    if (cypressVal !== undefined && cypressVal !== "") {
      return cypressVal;
    }
  }

  if (typeof process !== "undefined" && process.env && process.env[name]) {
    return process.env[name];
  }

  return defaultValue;
};

const testConfig = {
  environment: getEnvVar("TEST_ENV", "local"),
  baseUrl: getEnvVar("CYPRESS_BASE_URL", "http://localhost:8080"),
  // In the browser, always call the API on the same server as the UI.
  apiBaseUrl:
    typeof Cypress !== "undefined"
      ? Cypress.config("baseUrl")
      : getEnvVar("CYPRESS_BASE_URL", "http://localhost:8080"),
  routes: {
    adminLogin: "/admin",
  },
  timeouts: {
    defaultCommandTimeout: 10000,
    pageLoadTimeout: 30000,
    requestTimeout: 10000,
  },
  getEnvVar,
};

module.exports = testConfig;
