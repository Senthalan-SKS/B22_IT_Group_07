import FormPage from '../common/FormPage';

class PlantFormPage extends FormPage {
  fields = {
    Name: { input: 'plant-name', error: 'plant-name-error' },
    Category: { input: 'plant-category', error: 'plant-category-error', type: 'select' },
    Price: { input: 'plant-price', error: 'plant-price-error' },
    Quantity: { input: 'plant-quantity', error: 'plant-quantity-error' },
  };
  submitId = 'plant-save';
  cancelId = 'plant-cancel';
}

export default new PlantFormPage();
