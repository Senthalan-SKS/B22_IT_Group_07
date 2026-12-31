import testConfig from "../../../config/testConfig";
import { buildUrl } from "../../../utils/helpers";

/**
 * Reusable base API client built on cy.request().
 * Returns Cypress response chains so assertions remain in step definitions.
 */
class ApiClient {
  constructor(baseUrl = testConfig.apiBaseUrl) {
    this.baseUrl = baseUrl;
  }

  request(method, endpoint, options = {}) {
    const { body, headers, qs, failOnStatusCode = false, ...rest } = options;

    return cy.request({
      method,
      url: buildUrl(this.baseUrl, endpoint),
      body,
      headers,
      qs,
      failOnStatusCode,
      ...rest,
    });
  }

  get(endpoint, options = {}) {
    return this.request("GET", endpoint, options);
  }

  post(endpoint, body, options = {}) {
    return this.request("POST", endpoint, { ...options, body });
  }

  put(endpoint, body, options = {}) {
    return this.request("PUT", endpoint, { ...options, body });
  }

  patch(endpoint, body, options = {}) {
    return this.request("PATCH", endpoint, { ...options, body });
  }

  delete(endpoint, options = {}) {
    return this.request("DELETE", endpoint, options);
  }
}

export default new ApiClient();
