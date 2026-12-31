/**
 * Logs a structured step message in the Cypress command log.
 * @param {string} message - Descriptive message for the current test step.
 */
export function logStep(message) {
  cy.log(`[QA-Framework] ${message}`);
}

/**
 * Joins a base URL and relative path without duplicate slashes.
 * @param {string} baseUrl
 * @param {string} path
 * @returns {string}
 */
export function buildUrl(baseUrl, path) {
  const cleanBase = baseUrl.replace(/\/+$/, "");
  const cleanPath = path.startsWith("/") ? path : `/${path}`;
  return `${cleanBase}${cleanPath}`;
}
