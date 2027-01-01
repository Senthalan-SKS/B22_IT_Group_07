import FormPage from '../common/FormPage';

class CategoryFormPage extends FormPage {
  fields = {
    'Category Name': { input: 'category-name', error: 'category-name-error' },
    'Parent Category': { input: 'category-parent', error: 'category-parent-error', type: 'select' },
  };
  submitId = 'category-save';
  cancelId = 'category-cancel';
}

export default new CategoryFormPage();
