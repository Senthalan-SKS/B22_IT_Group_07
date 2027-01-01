// Shared by every page: finding elements by data-testid, and the alert at the top of the page.
// Page objects do not assert. They return elements or values, and the step decides what is correct.
export default class BasePage {
  byTestId(id) {
    return cy.get(`[data-testid="${id}"]`);
  }

  alert() {
    return cy.get('[data-testid="page-alert"] .alert, [data-testid="login-alert"] .alert');
  }

  title() {
    return this.byTestId('page-title');
  }
}
