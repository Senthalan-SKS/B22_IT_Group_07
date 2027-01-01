// Steps for the forms: Category, Plant, Sell Plant and Buy Plant.
import { Then, When } from '@badeball/cypress-cucumber-preprocessor';
import { formPage } from '../../../../pages/common/pageRegistry';
import { COLOURS, splitList } from '../../../../../utils/assertions';

/** Feature files write (empty) for a blank field. Spaces before and after a value are written as ␣. */
const toInput = (value) => (value === '(empty)' ? '' : value.replace(/␣/g, ' '));

When('I fill in the {string} form:', (form, table) => {
  Object.entries(table.rowsHash()).forEach(([field, value]) => formPage(form).fill(field, toInput(value)));
});

When('I submit the {string} form', (form) => formPage(form).submit());

When('I cancel the {string} form', (form) => formPage(form).cancel());

/** SRS section 8: validation errors are shown below the field in red. */
Then('the {string} form shows {string} in red below {string}', (form, message, field) => {
  formPage(form).error(field).should('be.visible').and('have.text', message).and('have.css', 'color', COLOURS.red);
});

Then('the {string} form shows these errors in red:', (form, table) => {
  Object.entries(table.rowsHash()).forEach(([field, message]) => {
    formPage(form).error(field).should('be.visible').and('have.text', message).and('have.css', 'color', COLOURS.red);
  });
});

/** Types each value into the field, submits, and checks the message. One step, many rows of data. */
Then('submitting these {string} values in the {string} form shows:', (field, form, table) => {
  table.hashes().forEach(({ value, message }) => {
    formPage(form).fill(field, toInput(value));
    formPage(form).submit();
    formPage(form).error(field).should('be.visible').and('have.text', message);
  });
});

Then('the {string} list in the {string} form offers only {string}', (field, form, values) => {
  formPage(form).options(field).should(($options) => {
    const offered = [...$options].filter((option) => option.value !== '').map((option) => option.textContent.trim());
    expect(offered).to.deep.eq(splitList(values));
  });
});

Then('the {string} list in the {string} form does not offer {string}', (field, form, name) => {
  formPage(form).options(field).should('have.length.greaterThan', 1)
    .then(($options) => expect([...$options].map((option) => option.textContent).join('|')).to.not.include(name));
});

/** Each option must be recognisable, either in its own text or by the group heading above it. */
Then('every {string} option in the {string} form identifies its parent:', (field, form, table) => {
  formPage(form).options(field).should(($options) => {
    const offered = [...$options].filter((option) => option.value !== '').map((option) => {
      const heading = option.closest('optgroup') ? `${option.closest('optgroup').label} > ` : '';
      const text = option.textContent.trim();
      return text.includes('>') ? text : heading + text;
    });
    expect(offered).to.have.members(table.raw().map(([label]) => label));
  });
});
