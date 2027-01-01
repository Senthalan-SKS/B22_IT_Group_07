import BasePage from '../common/BasePage';

class DashboardPage extends BasePage {
  figures = {
    'Main categories': 'dashboard-main-categories', 'Sub-categories': 'dashboard-sub-categories',
    'Total plants': 'dashboard-total-plants', 'Low stock': 'dashboard-low-stock',
    'Total sales': 'dashboard-total-sales', 'Total revenue': 'dashboard-total-revenue',
    'Total users': 'dashboard-total-users', 'Active users': 'dashboard-active-users',
    'Inactive users': 'dashboard-inactive-users',
  };

  figure(name) {
    return this.byTestId(this.figures[name]);
  }

  /** Reads one figure as a number, after the page has replaced its "…" placeholder. */
  readFigure(name) {
    return this.figure(name).should(($el) => expect($el.text(), `${name} has loaded`).to.match(/^[\d,.]+$/))
      .then(($el) => Number($el.text().replace(/,/g, '')));
  }

  openLink(name) {
    cy.contains('.card-link', name).click();
  }
}

export default new DashboardPage();
