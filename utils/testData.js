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

/**
 * Yields the login of the default client account.
 * Override via CYPRESS_CLIENT_USERNAME and CYPRESS_CLIENT_PASSWORD.
 */
export function getClientCredentials() {
  return cy.env(["CLIENT_USERNAME", "CLIENT_PASSWORD"]).then((env = {}) => ({
    username: env.CLIENT_USERNAME || "user",
    password: env.CLIENT_PASSWORD || "User@123",
  }));
}
