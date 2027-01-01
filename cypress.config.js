const { defineConfig } = require("cypress");
const createBundler = require("@bahmutov/cypress-esbuild-preprocessor");
const {
  addCucumberPreprocessorPlugin,
} = require("@badeball/cypress-cucumber-preprocessor");
const {
  createEsbuildPlugin,
} = require("@badeball/cypress-cucumber-preprocessor/esbuild");
const testConfig = require("./config/testConfig");
const database = require("./utils/database");
const { sendInParallel } = require("./utils/parallelRequests");

module.exports = defineConfig({
  viewportWidth: 1366,
  viewportHeight: 850,
  // For a demo: --expose "pauseMs=1000" waits after every step.
  expose: { pauseMs: 0 },
  e2e: {
    baseUrl: testConfig.baseUrl,
    specPattern: "cypress/e2e/**/*.feature",
    defaultCommandTimeout: testConfig.timeouts.defaultCommandTimeout,
    pageLoadTimeout: testConfig.timeouts.pageLoadTimeout,
    requestTimeout: testConfig.timeouts.requestTimeout,
    screenshotOnRunFailure: true,
    screenshotsFolder: "cypress/screenshots",
    videosFolder: "cypress/videos",

    async setupNodeEvents(on, config) {
      await addCucumberPreprocessorPlugin(on, config);

      on(
        "file:preprocessor",
        createBundler({
          plugins: [createEsbuildPlugin(config)],
        })
      );

      on("task", {
        "db:reset": () => database.reset(),
        "db:setSaleDate": ({ saleId, soldAt }) => database.setSaleDate(saleId, soldAt),
        "db:setSaleCustomer": ({ saleId, username }) => database.setSaleCustomer(saleId, username),
        "db:setRegisteredDate": ({ username, registeredAt }) => database.setRegisteredDate(username, registeredAt),
        "api:parallel": (requests) => sendInParallel(config.baseUrl, requests),
      });

      return config;
    },
  },
});