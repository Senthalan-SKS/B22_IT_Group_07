// The Admin top bar and menu, and the Client header.
import BasePage from './BasePage';

class Navigation extends BasePage {
  adminTopBar() { return cy.get('.admin-topbar .navbar-brand'); }

  openAdminMenu(name) { cy.get('#admin-menu').contains('a', name).click(); }

  logoutFromAdmin() { this.byTestId('nav-logout').click(); }

  logoutFromClient() { this.byTestId('header-logout').click(); }
}

export default new Navigation();
