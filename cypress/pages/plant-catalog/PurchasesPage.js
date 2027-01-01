import ListPage from '../common/ListPage';

class PurchasesPage extends ListPage {
  prefix = 'purchase';
  rowSelector = '#purchases-body tr[data-id]';
  keyColumn = 'Plant';
  columns = {
    Plant: '.purchase-plant', Quantity: '.purchase-quantity', 'Unit Price': '.purchase-unit-price',
    'Total Price': '.purchase-total', 'Purchase Date': '.purchase-date',
  };
}

export default new PurchasesPage();
