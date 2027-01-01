import ListPage from '../common/ListPage';

class CatalogPage extends ListPage {
  prefix = 'catalog';
  rowSelector = '[data-testid="plant-grid"] .plant-card';
  keyColumn = 'Name';
  columns = { Name: '.plant-name', Category: '.plant-category', Price: '.plant-price', Stock: '.stock-badge' };
  filters = { Category: 'catalog-category-filter' };

  /** The catalog has one sort list instead of clickable headers. */
  sortBy(column, direction) {
    const value = `${column.toLowerCase()}-${direction === 'ascending' ? 'asc' : 'desc'}`;
    this.byTestId('catalog-sort').select(value);
  }

  badge(plant) {
    return this.cell(plant, 'Stock');
  }

  buyButton(plant) {
    return this.row(plant).find('.btn-buy');
  }

  openPlant(plant) {
    this.cell(plant, 'Name').click();
  }
}

export default new CatalogPage();
