import FormPage from '../common/FormPage';

class BuyPlantPage extends FormPage {
  fields = { Quantity: { input: 'buy-quantity', error: 'buy-quantity-error' } };
  submitId = 'confirm-purchase';
  cancelId = 'cancel-purchase';

  plantName() { return this.byTestId('buy-plant-name'); }

  unitPrice() { return this.byTestId('buy-unit-price'); }

  availableStock() { return this.byTestId('buy-available-stock'); }

  totalPrice() { return this.byTestId('buy-total-price'); }

  outOfStockMessage() { return this.byTestId('out-of-stock-message'); }
}

export default new BuyPlantPage();
