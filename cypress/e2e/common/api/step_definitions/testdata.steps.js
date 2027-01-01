// Given steps: prepare the data a scenario needs, through the API because it is fast.
import { Given, When } from '@badeball/cypress-cucumber-preprocessor';
import categoryApi from '../../../../api/category-management/CategoryApi';
import plantApi from '../../../../api/plant-management/PlantApi';
import salesApi from '../../../../api/sales-management/SalesApi';
import userApi from '../../../../api/user-management-dashboard/UserApi';
import clientApi from '../../../../api/plant-catalog/ClientApi';
import { idOf, scenario } from '../../../../../utils/scenarioData';

Given('these categories exist:', (table) => {
  table.hashes().forEach(({ name, parent }) => categoryApi.createCategory(name, parent));
});

Given('these plants exist:', (table) => {
  table.hashes().forEach((plant) => plantApi.createPlant(plant));
});

Given('{int} plants named {string} exist in {string}', (count, name, category) => {
  for (let i = 1; i <= count; i += 1) {
    plantApi.createPlant({ name: `${name} ${String(i).padStart(2, '0')}`, category, price: '10.00', quantity: 10 });
  }
});

// customer: "Admin" = sold in the Admin App, "user" = bought by the default client.
// sold on: optional, yyyy-mm-dd hh:mm in UTC.
Given('these sales exist:', (table) => {
  table.hashes().forEach((row) => {
    const sale = row.customer === 'Admin' ? salesApi.sell(row.plant, row.quantity) : clientApi.buy(row.plant, row.quantity);
    sale.then(({ id }) => {
      if (row['sold on']) cy.task('db:setSaleDate', { saleId: id, soldAt: `${row['sold on']}:00` });
    });
  });
});

Given('the price of {string} is changed to {string}', (plant, price) => plantApi.changePrice(plant, price));

Given('the sale of {string} has been deleted', (plant) => salesApi.deleteSale(idOf('sale', plant)));

Given('client {string} is registered with password {string}', (username, password) => clientApi.register(username, password));

Given('client {string} registered on {string}', (username, date) => {
  cy.task('db:setRegisteredDate', { username, registeredAt: `${date} 06:00:00` });
});

When('the Admin deactivates client {string}', (username) => userApi.deactivateUser(username));

Given('client {string} has logged in and the token is saved as {string}', (username, tokenName) => {
  clientApi.login(username).then((login) => { scenario.tokens[tokenName] = login.token; });
});

Given('the ID of user {string} is known', (username) => {
  userApi.findUser(username).then((user) => expect(user, `user ${username}`).to.exist);
});

When('the Admin sells {int} of {string} in the meantime', (quantity, plant) => salesApi.sell(plant, quantity));

Given('the purchase of {string} belongs to client {string}', (plant, username) => {
  cy.task('db:setSaleCustomer', { saleId: idOf('sale', plant), username });
});

// The 3 sub-categories and 14 plants of the M6 test cases, from cypress/fixtures/plant-catalog/catalog.json.
Given('the plant catalog test data exists', () => {
  cy.fixture('plant-catalog/catalog.json').then(({ categories, plants }) => {
    categories.forEach(({ name, parent }) => categoryApi.createCategory(name, parent));
    plants.forEach((plant) => plantApi.createPlant(plant));
  });
});
