// M1 Access control
import { When } from '@badeball/cypress-cucumber-preprocessor';
import { sendOk } from '../../../../api/common/ApiSession';

/**
 * Cypress controls one tab only. A logout in a second tab does two things to the first one:
 * the server cancels the token and the stored session disappears. This step does exactly that.
 */
When('the Admin logs out in another tab', () => {
  cy.window().then((win) => {
    const { token } = JSON.parse(win.localStorage.getItem('qa.admin.session'));
    sendOk('POST', '/api/admin/auth/logout', { token })
      .then(() => win.localStorage.removeItem('qa.admin.session'));
  });
});
