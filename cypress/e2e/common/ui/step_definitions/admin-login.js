import { Given, When, Then } from "@badeball/cypress-cucumber-preprocessor";

Given("I open the admin login page", () => {
    cy.visit("http://localhost:8080/admin");
});

When("I enter valid admin credentials", () => {
    cy.get('[data-testid="login-username"]').type("admin");
    cy.get('[data-testid="login-password"]').type("Admin@123");
});

When("I click the login button", () => {
    cy.get('[data-testid="login-submit"]').click();
});

Then("I should see the admin dashboard", () => {
    cy.url().should("not.include", "/login");
});