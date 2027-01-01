// Steps for every list: Categories, Plants, Sales, Users, Catalog and My Purchases.
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import { listPage } from '../../../../pages/common/pageRegistry';
import { COLOURS, expectListOrder, splitList } from '../../../../../utils/assertions';

const texts = ($elements) => [...$elements].map((element) => element.textContent.trim());
const numbers = ($elements) => texts($elements).map((text) => Number(text.replace(/,/g, '')));

When('I search the {string} list for {string}', (list, text) => listPage(list).search(text));

When('I filter the {string} list by {string} = {string}', (list, filter, option) => listPage(list).filterBy(filter, option));

When('I sort the {string} list by {string} {word}', (list, column, direction) => listPage(list).sortBy(column, direction));

When('I reset the {string} list', (list) => listPage(list).reset());

When('I go to page {int} of the {string} list', (number, list) => listPage(list).goToPage(number));

When('I click {string} for {string} in the {string} list', (action, key, list) => listPage(list).clickAction(key, action));

Then('the {string} list shows only {string} in {string}', (list, values, column) => {
  const expected = splitList(values);
  listPage(list).values(column).should(($cells) => expect(texts($cells), column).to.deep.eq(expected));
});

Then('the {string} list shows {int} row(s)', (list, count) => listPage(list).rows().should('have.length', count));

Then('the {string} list does not show {string}', (list, key) => {
  const page = listPage(list);
  // The list must have loaded (rows, or the "nothing found" text) before we can say something is missing.
  cy.get('[data-testid="list-summary"], [data-testid$="-empty"]').should(($el) => expect($el.text()).to.not.eq(''));
  cy.get('body').should(($body) =>
    expect(texts($body.find(`${page.rowSelector} ${page.columns[page.keyColumn]}`))).to.not.include(key));
});

Then('the {string} list shows {string}', (list, key) => listPage(list).row(key).should('be.visible'));

Then('{string} in the {string} list has:', (key, list, table) => {
  Object.entries(table.rowsHash()).forEach(([column, value]) => {
    listPage(list).cell(key, column).should(($cell) => expect($cell.text().trim(), column).to.eq(value));
  });
});

Then('the {string} column of the {string} list is sorted {word}', (column, list, direction) => {
  listPage(list).values(column).should(($cells) => expectListOrder(texts($cells), direction, column));
});

Then('the numbers in {string} of the {string} list are sorted {word}', (column, list, direction) => {
  listPage(list).values(column).should(($cells) => expectListOrder(numbers($cells), direction, column));
});

Then('every {string} in the {string} list contains {string} in any letter case', (column, list, text) => {
  listPage(list).values(column).should(($cells) => {
    expect($cells).to.have.length.greaterThan(0);
    texts($cells).forEach((value) => expect(value.toLowerCase()).to.include(text.toLowerCase()));
  });
});

Then('every {string} in the {string} list has two decimal places', (column, list) => {
  listPage(list).values(column).should(($cells) => {
    expect($cells).to.have.length.greaterThan(0);
    texts($cells).forEach((value) => expect(value).to.match(/^[\d,]+\.\d{2}$/));
  });
});

Then('the {string} list has the columns {string}', (list, columns) => {
  listPage(list).rows().should('exist');
  cy.get('thead th').should(($headers) => expect(texts($headers)).to.deep.eq(splitList(columns)));
});

Then('the {string} list says {string}', (list, message) => {
  cy.get('[data-testid$="-empty"]').should('be.visible').and('have.text', message);
  cy.get('body').should(($body) => expect($body.find(listPage(list).rowSelector)).to.have.length(0));
});

Then('the search box of the {string} list is empty', (list) => listPage(list).searchBox().should('have.value', ''));

Then('the {string} action is available for {string} in the {string} list', (action, key, list) => {
  listPage(list).row(key).contains('a, button', action).should('be.visible');
});

Then('the {string} badge of {string} in the {string} list is {string} in {word}', (column, key, list, text, colour) => {
  listPage(list).cell(key, column).should(($badge) => {
    expect($badge.text().trim()).to.eq(text);
    expect($badge.css('background-color'), `${text} badge colour`).to.eq(COLOURS[colour]);
  });
});

Then('the {string} filter of the {string} list offers:', (filter, list, table) => {
  const groups = table.hashes();
  listPage(list).filterBox(filter).find('optgroup').should(($groups) => {
    const actual = [...$groups].map((group) => ({
      main: group.label,
      // The first option of each group is "All <main category>".
      'sub-categories': texts(group.querySelectorAll('option')).slice(1).join(', '),
    }));
    expect(actual).to.deep.eq(groups);
  });
});

Then('the {string} list starts with {string} in {string}', (list, values, column) => {
  const expected = splitList(values);
  listPage(list).values(column).should(($cells) => expect(texts($cells).slice(0, expected.length)).to.deep.eq(expected));
});

Then('the {string} of {string} in the {string} list is filled in', (column, key, list) => {
  listPage(list).cell(key, column).should(($cell) => expect($cell.text().trim(), column).to.not.eq(''));
});
