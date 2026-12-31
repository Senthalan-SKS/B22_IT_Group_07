const { defineConfig } = require("cypress");
const createBundler = require("@bahmutov/cypress-esbuild-preprocessor");
const {
  addCucumberPreprocessorPlugin,
} = require("@badeball/cypress-cucumber-preprocessor");
const {
  createEsbuildPlugin,
} = require("@badeball/cypress-cucumber-preprocessor/esbuild");
const testConfig = require("./config/testConfig");

module.exports = defineConfig({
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

      return config;
    },
  },
});