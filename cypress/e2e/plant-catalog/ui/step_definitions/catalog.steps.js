// Steps used only by the Plant Catalog and Plant Details
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import catalogPage from '../../../../pages/plant-catalog/CatalogPage';
import plantDetailsPage from '../../../../pages/plant-catalog/PlantDetailsPage';
import { COLOURS } from '../../../../../utils/assertions';

// ---- Catalog ------------------------------------------------------------------------------

When('I click the plant name {string}', (plant) => catalogPage.openPlant(plant));

Then('{string} has a(n) {word} {string} badge', (plant, colour, text) => {
  catalogPage.badge(plant).should('have.text', text).and('have.css', 'background-color', COLOURS[colour]);
});

Then('the Buy button of {string} is {word}', (plant, state) => catalogPage.buyButton(plant).should(`be.${state}`));

Then('clicking Buy on {string} does not leave the catalog', (plant) => {
  catalogPage.buyButton(plant).click({ force: true });
  cy.wait(500); // time in which a wrong redirect would happen
  cy.location('pathname').should('eq', '/client/plants');
});

Then('the card of {string} does not show the number {string}', (plant, number) => {
  catalogPage.row(plant).invoke('text').should('not.match', new RegExp(`(^|[^\\d.])${number}([^\\d.]|$)`));
});

// ---- Plant details --------------------------------------------------------------------------

Then('the details page shows {string}, {string}, {string} and a {word} {string} badge', (name, category, price, colour, badge) => {
  plantDetailsPage.name().should('have.text', name);
  plantDetailsPage.category().should('have.text', category);
  plantDetailsPage.price().should('have.text', price);
  plantDetailsPage.badge().should('have.text', badge).and('have.css', 'background-color', COLOURS[colour]);
  plantDetailsPage.buyButton().should('be.visible').and('be.enabled');
});

When('I click Back to Catalog', () => plantDetailsPage.backToCatalog());
