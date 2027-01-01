import ListPage from '../common/ListPage';

class SalesListPage extends ListPage {
  prefix = 'sale';
  rowSelector = '#sales-body tr[data-id]';
  keyColumn = 'Plant';
  columns = {
    Plant: '.sale-plant', Quantity: '.sale-quantity', 'Total price': '.sale-total',
    'Sold date': '.sale-date', Customer: '.sale-customer',
  };
  filters = { 'Customer type': 'sale-customer-type' };

  /** Dates as yyyy-mm-dd. */
  filterByDate(from, to) {
    this.byTestId('sale-sold-from').type(from);
    this.byTestId('sale-sold-to').type(to);
    this.byTestId('sale-search-button').click();
  }

  dateError() {
    return this.byTestId('sale-sold-to-error');
  }
}

export default new SalesListPage();
