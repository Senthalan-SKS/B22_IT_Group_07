// Steps used only by Plant Management
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import plantListPage from '../../../../pages/plant-management/PlantListPage';

When('I click Add Plant', () => plantListPage.addButton().click());

Then('the Add Plant button is shown', () => plantListPage.addButton().should('be.visible'));
