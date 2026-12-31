/**
 * Yields admin login credentials from Cypress cy.env(),
 * falling back to the local QA Training Application test account.
 * Override via CYPRESS_ADMIN_USERNAME and CYPRESS_ADMIN_PASSWORD.
 */
export function getAdminCredentials() {
  return cy.env(["ADMIN_USERNAME", "ADMIN_PASSWORD"]).then((env = {}) => ({
    username: env.ADMIN_USERNAME || "admin",
    password: env.ADMIN_PASSWORD || "Admin@123",
  }));
}
