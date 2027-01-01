// The "Are you sure?" prompt shown before a delete or a deactivation.
import BasePage from './BasePage';

class ConfirmPrompt extends BasePage {
  dialog() { return this.byTestId('confirm-dialog'); }

  message() { return this.byTestId('confirm-message'); }

  /** Bootstrap ignores clicks while the prompt is still sliding in, so wait until it is fully open. */
  waitUntilOpen() { this.dialog().should('be.visible').and('have.css', 'opacity', '1').find('.modal-dialog').should('have.css', 'transform', 'none'); }

  confirm() {
    this.waitUntilOpen();
    this.byTestId('confirm-ok').click();
  }

  cancel() {
    this.waitUntilOpen();
    this.byTestId('confirm-cancel').click();
  }
}

export default new ConfirmPrompt();
