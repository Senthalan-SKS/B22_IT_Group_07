// Shared by the pages that show a list: search, filters, sorting, paging and rows.
import BasePage from './BasePage';

export default class ListPage extends BasePage {
  // Each list page sets these.
  prefix = '';        // start of its data-testid values, for example "plant" in "plant-search"
  rowSelector = '';   // one record
  keyColumn = '';     // the column that identifies a record
  columns = {};       // column name on screen -> CSS class of its value
  filters = {};       // filter name on screen -> data-testid

  search(text) {
    this.byTestId(`${this.prefix}-search`).clear();
    if (text) this.byTestId(`${this.prefix}-search`).type(text);
    this.byTestId(`${this.prefix}-search-button`).click();
  }

  searchBox() {
    return this.byTestId(`${this.prefix}-search`);
  }

  reset() {
    this.byTestId(`${this.prefix}-reset-button`).click();
  }

  filterBox(name) {
    return this.byTestId(this.filters[name]);
  }

  filterBy(name, option) {
    this.filterBox(name).find('option').contains(new RegExp(`^${option}$`)).then(($option) => {
      this.filterBox(name).select($option.val());
    });
  }

  header(name) {
    return cy.contains('th', new RegExp(`^${name}`));
  }

  /** Clicks the column header until it is sorted the way we want. */
  sortBy(column, direction) {
    this.header(column).invoke('attr', 'aria-sort').then((current) => {
      if (current !== direction) {
        this.header(column).find('button').click();
        this.sortBy(column, direction);
      }
    });
  }

  goToPage(number) {
    this.byTestId('pagination').find(`button[aria-label="Page ${number}"]`).click();
  }

  rows() {
    return cy.get(this.rowSelector);
  }

  values(column) {
    return cy.get(`${this.rowSelector} ${this.columns[column]}`);
  }

  row(key) {
    const exactText = new RegExp(`^${key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}$`);
    return cy.contains(`${this.rowSelector} ${this.columns[this.keyColumn]}`, exactText).closest(this.rowSelector);
  }

  cell(key, column) {
    return this.row(key).find(this.columns[column]);
  }

  clickAction(key, action) {
    this.row(key).contains('a, button', action).click();
  }
}
