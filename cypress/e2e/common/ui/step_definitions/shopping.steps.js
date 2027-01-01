// Buying a plant and My Purchases. In common, because several modules check what happens after a purchase.
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import clientApi from '../../../../api/plant-catalog/ClientApi';
import buyPlantPage from '../../../../pages/plant-catalog/BuyPlantPage';
import catalogPage from '../../../../pages/plant-catalog/CatalogPage';
import plantListPage from '../../../../pages/plant-management/PlantListPage';
import salesListPage from '../../../../pages/sales-management/SalesListPage';
import { listPage } from '../../../../pages/common/pageRegistry';

When('I click Buy on {string}', (plant) => catalogPage.buyButton(plant).click());

// ---- Buy Plant --------------------------------------------------------------------------------

Then('the Buy Plant page shows:', (table) => {
  const expected = table.rowsHash();
  buyPlantPage.plantName().should('have.text', expected.Plant);
  buyPlantPage.unitPrice().should('have.text', expected['Unit Price']);
  buyPlantPage.availableStock().should('have.text', expected['Available Stock']);
  buyPlantPage.input('Quantity').should('have.value', expected.Quantity);
  buyPlantPage.totalPrice().should('have.text', expected['Total Price']);
});

Then('the available stock on the Buy Plant page is {string}', (stock) => buyPlantPage.availableStock().should('have.text', stock));

When('I enter the quantity {string}', (quantity) => buyPlantPage.fill('Quantity', quantity));

Then('the Total Price is {string}', (total) => buyPlantPage.totalPrice().should('have.text', total));

Then('the Buy Plant page says the plant is out of stock', () => {
  buyPlantPage.outOfStockMessage().should('be.visible').and('contain.text', 'This plant is out of stock');
});

Then('the Confirm Purchase button is disabled', () => buyPlantPage.submitButton().should('be.disabled'));

// ---- My Purchases -----------------------------------------------------------------------------

Then('the client has {int} purchase(s)', (count) => {
  clientApi.purchases().then((purchases) => expect(purchases, 'purchases').to.have.length(count));
});

/** The API gives UTC. The page must show the same moment in Sri Lanka time, 24-hour format. */
Then('the purchase date of {string} is shown in Sri Lanka time', (plant) => {
  clientApi.purchases().then((purchases) => {
    const { purchaseDate } = purchases.find((purchase) => purchase.plantName === plant);
    const expected = new Date(purchaseDate).toLocaleString('en-GB', {
      timeZone: 'Asia/Colombo', day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit', hour12: false,
    });
    listPage('My Purchases').cell(plant, 'Purchase Date').should('have.text', expected);
  });
});

// ---- Effects seen in the Admin App ----------------------------------------------------------

Then('the Low badge is shown for {string}', (plant) => plantListPage.row(plant).find('.badge-low').should('be.visible').and('have.text', 'Low'));

Then('no Low badge is shown for {string}', (plant) => plantListPage.row(plant).find('.badge-low').should('not.exist'));

Then('the sold date of {string} is today', (plant) => {
  const today = new Date().toLocaleDateString('en-GB', { timeZone: 'Asia/Colombo', day: '2-digit', month: 'short', year: 'numeric' });
  salesListPage.cell(plant, 'Sold date').should('contain.text', today);
});
