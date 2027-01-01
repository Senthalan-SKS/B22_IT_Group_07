// Steps for the API test cases.
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import { send, sendOk, tokenFor } from '../../../../api/common/ApiSession';
import plantApi from '../../../../api/plant-management/PlantApi';
import salesApi from '../../../../api/sales-management/SalesApi';
import { resolveIds, scenario } from '../../../../../utils/scenarioData';
import { expectListOrder, expectToInclude, splitList } from '../../../../../utils/assertions';

const lastResponse = () => scenario.responses[scenario.responses.length - 1];
const content = () => {
  const { data } = lastResponse().body;
  return Array.isArray(data) ? data : data.content;
};
const keep = (response) => scenario.responses.push(response);

function sendAs(method, path, tokenChain, body, contentType) {
  tokenChain.then((token) => {
    send(method, resolveIds(path), { token, body: body && resolveIds(body), contentType }).then(keep);
  });
}

function expectFieldErrors(expectedStatus, errors) {
  cy.then(() => {
    const { status, body } = lastResponse();
    expect(status, `status (body: ${JSON.stringify(body)})`).to.eq(expectedStatus);
    expect(body.success, 'success').to.eq(false);
    expect(body.message, 'message').to.eq('Validation failed');
    expect(body.errors, 'errors').to.deep.eq(errors);
  });
}

/** A saved token name such as "old token", or the literal token text. */
const named = (token) => cy.wrap(scenario.tokens[token] || token, { log: false });

// ---- Requests ---------------------------------------------------------------------------

When(/^I send (GET|POST|PUT|PATCH|DELETE) "([^"]*)" as (admin|client|guest)$/, (method, path, role) =>
  sendAs(method, path, tokenFor(role)));

When(/^I send (POST|PUT) "([^"]*)" as (admin|client|guest) with body:$/, (method, path, role, body) =>
  sendAs(method, path, tokenFor(role), body));

When(/^I send (POST|PUT) "([^"]*)" as (admin|client) with the plain text "([^"]*)"$/, (method, path, role, text) =>
  sendAs(method, path, tokenFor(role), text, 'text/plain'));

When(/^I send (GET|POST|PATCH|DELETE) "([^"]*)" with token "([^"]*)"$/, (method, path, token) =>
  sendAs(method, path, named(token)));

When(/^I send POST "([^"]*)" with token "([^"]*)" and body:$/, (path, token, body) =>
  sendAs('POST', path, named(token), body));

When('I send POST {string} as client {int} times at the same moment with body:', (path, times, body) => {
  tokenFor('client').then((token) => {
    const request = { method: 'POST', path, token, body: resolveIds(body) };
    cy.task('api:parallel', Array(times).fill(request)).then((responses) => { scenario.responses = responses; });
  });
});

// ---- Status, message and body -------------------------------------------------------------

Then('the response status is {int}', (status) => {
  cy.then(() => expect(lastResponse().status, `status (body: ${JSON.stringify(lastResponse().body)})`).to.eq(status));
});

Then('the response is {int} with the message {string}', (status, message) => {
  cy.then(() => {
    const { status: actual, body } = lastResponse();
    expect(actual, `status (body: ${JSON.stringify(body)})`).to.eq(status);
    expect(body.success, 'success').to.eq(status < 400);
    expect(body.message, 'message').to.eq(message);
  });
});

Then('the response is {int} and success is {word}', (status, success) => {
  cy.then(() => {
    const { status: actual, body } = lastResponse();
    expect(actual, `status (body: ${JSON.stringify(body)})`).to.eq(status);
    expect(body.success, 'success').to.eq(success === 'true');
    expect(body.message, 'message').to.be.a('string').and.not.be.empty;
  });
});

/** 400 "Validation failed", with exactly these field messages and no others. */
Then('the request is refused with these field errors:', (table) => expectFieldErrors(400, table.rowsHash()));

Then('the request is refused with status {int} and these field errors:', (status, table) => expectFieldErrors(status, table.rowsHash()));

/** Only the fields written in the feature file are compared. */
Then('the response data includes:', (json) => {
  cy.then(() => expectToInclude(lastResponse().body.data, JSON.parse(resolveIds(json)), 'data'));
});

Then('the response has no data', () => {
  cy.then(() => expect(lastResponse().body).to.not.have.property('data'));
});

Then('the message starts with {string} and lists {string}', (start, allowed) => {
  cy.then(() => {
    const { message } = lastResponse().body;
    expect(message).to.match(new RegExp(`^${start}`));
    splitList(allowed).forEach((field) => expect(message).to.include(field));
  });
});

// ---- Lists --------------------------------------------------------------------------------

Then('the listed {string} values are {string}', (field, values) => {
  cy.then(() => expect(content().map((item) => String(item[field])), field).to.deep.eq(splitList(values)));
});

Then('the list is empty', () => {
  cy.then(() => expect(content(), 'list').to.have.length(0));
});

Then('{int} records are listed', (count) => {
  cy.then(() => expect(content(), 'list').to.have.length(count));
});

Then('the list is sorted by {string} {word}', (field, direction) => {
  cy.then(() => expectListOrder(content().map((item) => item[field]), direction, field));
});

Then('every listed {string} is {string}', (field, value) => {
  cy.then(() => {
    expect(content(), 'list').to.not.be.empty;
    content().forEach((item) => expect(String(item[field]), field).to.eq(value));
  });
});

Then('every listed {string} contains {string} in any letter case', (field, text) => {
  cy.then(() => {
    expect(content(), 'list').to.not.be.empty;
    const fields = field.split(' or ');
    content().forEach((item) => {
      const combined = fields.map((name) => item[name]).join(' ').toLowerCase();
      expect(combined, field).to.include(text.toLowerCase());
    });
  });
});

Then('the list contains a record with:', (json) => {
  cy.then(() => {
    const expected = JSON.parse(resolveIds(json));
    const found = content().some((item) => Object.entries(expected).every(([key, value]) => item[key] === value));
    expect(found, `a record with ${JSON.stringify(expected)} in ${JSON.stringify(content())}`).to.eq(true);
  });
});

Then('no listed {string} is {string}', (field, value) => {
  cy.then(() => expect(content().map((item) => item[field]), field).to.not.include(value));
});

Then('every listed {string} is a UTC date and time ending in Z', (field) => {
  cy.then(() => content().forEach((item) =>
    expect(item[field]).to.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/)));
});

// ---- Results in the store -------------------------------------------------------------------

Then('the stock of {string} is {int}', (plant, quantity) => {
  plantApi.getPlant(plant).then((data) => expect(data.quantity, `stock of ${plant}`).to.eq(quantity));
});

Then('{string} has {int} sale(s)', (plant, count) => {
  salesApi.salesOf(plant).then((sales) => expect(sales, `sales of ${plant}`).to.have.length(count));
});

Then('one request returns {int} and the other returns {int}', (first, second) => {
  cy.then(() => expect(scenario.responses.map((response) => response.status).sort()).to.deep.eq([first, second]));
});

Then('the refused request has the message {string}', (message) => {
  cy.then(() => expect(scenario.responses.find((response) => response.status >= 400).body.message).to.eq(message));
});

Then('the dashboard low stock count equals the number of plants below {int}', (limit) => {
  cy.then(() => {
    const { lowStock } = lastResponse().body.data.plants;
    tokenFor('admin')
      .then((token) => sendOk('GET', '/api/admin/plants?size=100', { token }))
      .then((page) => expect(lowStock).to.eq(page.content.filter((plant) => plant.quantity < limit).length));
  });
});

Then('the dashboard client total equals active plus inactive and the users list total', () => {
  cy.then(() => {
    const { users } = lastResponse().body.data;
    expect(users.total).to.eq(users.active + users.inactive);
    tokenFor('admin')
      .then((token) => sendOk('GET', '/api/admin/users?size=100', { token }))
      .then((page) => expect(users.total).to.eq(page.totalElements));
  });
});
