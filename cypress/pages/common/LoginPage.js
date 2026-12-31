import testConfig from "../../../config/testConfig";

/**
 * Page Object for the Admin Login page.
 * Encapsulates selectors and browser actions without embedding assertions.
 */
class LoginPage {
  constructor() {
    this.selectors = {
      usernameInput: '[data-testid="login-username"]',
      passwordInput: '[data-testid="login-password"]',
      submitButton: '[data-testid="login-submit"]',
    };
  }

  visit() {
    cy.visit(testConfig.routes.adminLogin);
  }

  enterUsername(username) {
    cy.get(this.selectors.usernameInput).clear().type(username);
  }

  enterPassword(password) {
    cy.get(this.selectors.passwordInput).clear().type(password);
  }

  enterCredentials(username, password) {
    this.enterUsername(username);
    this.enterPassword(password);
  }

  clickLogin() {
    cy.get(this.selectors.submitButton).click();
  }

  login(username, password) {
    this.enterCredentials(username, password);
    this.clickLogin();
  }
}

export default new LoginPage();
