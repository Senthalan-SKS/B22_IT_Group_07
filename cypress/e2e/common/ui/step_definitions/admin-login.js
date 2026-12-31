import { Given, When, Then } from "@badeball/cypress-cucumber-preprocessor";
import LoginPage from "../../../../pages/common/LoginPage";
import { getAdminCredentials } from "../../../../../utils/testData";

Given("I open the admin login page", () => {
  LoginPage.visit();
});

When("I enter valid admin credentials", () => {
  getAdminCredentials().then(({ username, password }) => {
    LoginPage.enterCredentials(username, password);
  });
});

When("I click the login button", () => {
  LoginPage.clickLogin();
});

Then("I should see the admin dashboard", () => {
  cy.url().should("not.include", "/login");
});