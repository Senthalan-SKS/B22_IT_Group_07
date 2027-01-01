import { Before, AfterStep } from '@badeball/cypress-cucumber-preprocessor';
import { resetScenario } from '../../../../../utils/scenarioData';

// Every scenario starts from an empty store, so scenarios can run alone and in any order.
Before(() => {
  resetScenario();
  cy.task('db:reset', null, { log: false });
});

// For a demo: --expose "pauseMs=1000" waits after every step so people can follow.
AfterStep(() => {
  const pause = Number(Cypress.expose('pauseMs'));
  if (pause > 0) cy.wait(pause, { log: false });
});
