import ListPage from '../common/ListPage';

class PlantListPage extends ListPage {
  prefix = 'plant';
  rowSelector = '#plants-body tr[data-id]';
  keyColumn = 'Name';
  columns = { Name: '.plant-name', Category: '.category-sub', Price: '.plant-price', Quantity: '.quantity-value' };
  filters = { Category: 'plant-category-filter' };

  addButton() {
    return this.byTestId('add-plant');
  }
}

export default new PlantListPage();
