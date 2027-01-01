import FormPage from '../common/FormPage';

class SellPlantPage extends FormPage {
  fields = {
    Plant: { input: 'sell-plant-select', error: 'sell-plant-error', type: 'select' },
    Quantity: { input: 'sell-quantity', error: 'sell-quantity-error' },
  };
  submitId = 'sell-submit';
  cancelId = 'sell-cancel';
}

export default new SellPlantPage();
