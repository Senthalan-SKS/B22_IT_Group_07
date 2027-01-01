// Steps used by every UI feature: login, moving between pages, messages, the confirmation prompt.
import { Given, Then, When } from '@badeball/cypress-cucumber-preprocessor';
import { loginAs } from '../../../../api/common/ApiSession';
import clientApi from '../../../../api/plant-catalog/ClientApi';
import confirmPrompt from '../../../../pages/common/ConfirmPrompt';
import LoginPage from '../../../../pages/common/LoginPage';
import navigation from '../../../../pages/common/Navigation';
import pageMessages from '../../../../pages/common/PageMessages';
import { getAdminCredentials } from '../../../../../utils/testData';
import { resolveIds } from '../../../../../utils/scenarioData';

/** Logs in through the API and stores the session the way the app does, so the login form is not repeated. */
function storeSession(key, login) {
  window.localStorage.setItem(key, JSON.stringify({
    token: login.token, expiresAt: login.expiresAt, username: login.user.username, fullName: login.user.fullName,
  }));
}

Given('I am logged in to the Admin App', () => {
  getAdminCredentials()
    .then(({ username, password }) => loginAs('admin', username, password))
    .then((login) => storeSession('qa.admin.session', login));
});

Given('I am logged in to the Client App as {string}', (username) => {
  clientApi.login(username).then((login) => storeSession('qa.client.session', login));
});

When('I open {string}', (path) => {
  cy.then(() => cy.visit(resolveIds(path), { failOnStatusCode: false }));
});

When('I log in with username {string} and password {string}', (username, password) => LoginPage.login(username, password));

When('I log out of the Admin App', () => navigation.logoutFromAdmin());

When('I log out of the Client App', () => navigation.logoutFromClient());

When('I click {string} in the Admin menu', (name) => navigation.openAdminMenu(name));

Then('I am on the page {string}', (path) => {
  cy.then(() => cy.location('pathname').should('eq', resolveIds(path)));
});

Then('the page heading is {string}', (heading) => pageMessages.title().should('be.visible').and('have.text', heading));

Then('I see the success message {string}', (message) => {
  pageMessages.alert().should('be.visible').and('have.class', 'alert-success').find('.alert-text').should('have.text', message);
});

Then('I see the error message {string}', (message) => {
  pageMessages.alert().should('be.visible').and('have.class', 'alert-danger').find('.alert-text').should('have.text', message);
});

Then('I see the warning {string}', (message) => {
  pageMessages.alert().should('be.visible').and('have.class', 'alert-warning').find('.alert-text').should('have.text', message);
});

Then('no message is shown', () => pageMessages.alert().should('not.exist'));

Then('the page shows {string}', (text) => cy.contains('main :visible', text).should('be.visible'));

Then('the Admin top bar shows {string}', (text) => navigation.adminTopBar().should('have.text', text));

// ---- Confirmation prompt ------------------------------------------------------------------

Then('a confirmation prompt asks {string}', (question) => confirmPrompt.message().should('be.visible').and('have.text', question));

Then('no confirmation prompt is shown', () => confirmPrompt.dialog().should('not.exist'));

When('I confirm the prompt', () => confirmPrompt.confirm());

When('I cancel the prompt', () => {
  confirmPrompt.cancel();
  confirmPrompt.dialog().should('not.be.visible');
  // Proving that nothing happens needs a short moment in which something could have happened.
  cy.wait(500);
});

