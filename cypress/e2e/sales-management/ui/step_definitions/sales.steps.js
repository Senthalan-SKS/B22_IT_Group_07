// Steps used only by Sales Management
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import salesListPage from '../../../../pages/sales-management/SalesListPage';

When('I filter the sales from {string} to {string}', (from, to) => salesListPage.filterByDate(from, to));

Then('the date filter shows the error {string}', (message) => salesListPage.dateError().should('be.visible').and('have.text', message));
