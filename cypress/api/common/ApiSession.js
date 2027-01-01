// Login tokens and raw requests, on top of ApiClient. It never fails on 4xx or 5xx: the test decides what is right.
import apiClient from './ApiClient';
import { getAdminCredentials, getClientCredentials } from '../../../utils/testData';
import { scenario } from '../../../utils/scenarioData';

/** body can be an object, or a string that is sent exactly as written (for example broken JSON). */
export function send(method, path, { token, body, contentType = 'application/json' } = {}) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body !== undefined) headers['Content-Type'] = contentType;
  return apiClient.request(method, path, {
    headers,
    body: body !== undefined && typeof body !== 'string' ? JSON.stringify(body) : body,
    followRedirect: false,
  });
}

/** For test setup only: stops with a clear message if the setup request itself was refused. */
export function sendOk(method, path, options) {
  return send(method, path, options).then((response) => {
    if (response.status >= 300) {
      throw new Error(`Test setup failed: ${method} ${path} returned ${response.status} ${JSON.stringify(response.body)}`);
    }
    return response.body.data;
  });
}

export function loginAs(role, username, password) {
  const path = role === 'admin' ? '/api/admin/auth/login' : '/api/client/public/auth/login';
  return sendOk('POST', path, { body: { username, password } });
}

/** Token of the default admin or client account, requested once per scenario. */
export function tokenFor(role) {
  return cy.then(() => {
    if (role === 'guest') return cy.wrap(undefined, { log: false });
    if (scenario.tokens[role]) return cy.wrap(scenario.tokens[role], { log: false });
    const credentials = role === 'admin' ? getAdminCredentials() : getClientCredentials();
    return credentials
      .then(({ username, password }) => loginAs(role, username, password))
      .then((login) => {
        scenario.tokens[role] = login.token;
        return login.token;
      });
  });
}

/** An Admin request for test setup. path and body are functions, so IDs are read when the request is sent. */
export function asAdmin(method, path, body = () => undefined) {
  return tokenFor('admin').then((token) => sendOk(method, path(), { token, body: body() }));
}
