// Steps used only by User Management and the Dashboard
import { Given, Then, When } from '@badeball/cypress-cucumber-preprocessor';
import dashboardPage from '../../../../pages/user-management-dashboard/DashboardPage';
import { listPage } from '../../../../pages/common/pageRegistry';
import { scenario } from '../../../../../utils/scenarioData';

When('I click {string} on the Dashboard', (link) => dashboardPage.openLink(link));

Given('I note the Dashboard figures', () => {
  cy.visit('/admin/dashboard');
  Object.keys(dashboardPage.figures).forEach((name) => {
    dashboardPage.readFigure(name).then((value) => { scenario.noted[name] = value; });
  });
});

Then('the Dashboard figures have changed by:', (table) => {
  cy.visit('/admin/dashboard');
  Object.entries(table.rowsHash()).forEach(([name, change]) => {
    dashboardPage.readFigure(name).then((value) => {
      expect(Number((value - scenario.noted[name]).toFixed(2)), `change in ${name}`).to.eq(Number(change));
    });
  });
});

Then('the Dashboard shows {string} as {string}', (name, value) => dashboardPage.figure(name).should('have.text', value));

When('I count the rows of the Users list for the status filters All, Active and Inactive', () => {
  const users = listPage('Users');
  ['All', 'Active', 'Inactive'].forEach((status) => {
    users.filterBy('Status', status);
    if (status !== 'All') {
      // Wait until the filtered list is on screen: every badge shows the chosen status.
      users.values('Status').should(($badges) => [...$badges].forEach((badge) => expect(badge.textContent).to.eq(status)));
    }
    users.rows().then(($rows) => { scenario.noted[status] = $rows.length; });
  });
});

Then('the Client Users figures equal those counts', () => {
  dashboardPage.readFigure('Total users').should((value) => expect(value).to.eq(scenario.noted.All));
  dashboardPage.readFigure('Active users').should((value) => expect(value).to.eq(scenario.noted.Active));
  dashboardPage.readFigure('Inactive users').should((value) => expect(value).to.eq(scenario.noted.Inactive));
  cy.then(() => expect(scenario.noted.All).to.eq(scenario.noted.Active + scenario.noted.Inactive));
});
