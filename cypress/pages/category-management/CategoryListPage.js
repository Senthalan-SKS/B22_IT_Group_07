import ListPage from '../common/ListPage';

class CategoryListPage extends ListPage {
  prefix = 'category';
  rowSelector = '#categories-body tr[data-id]';
  keyColumn = 'Name';
  columns = { Name: '.category-name', Parent: '.category-parent' };
  filters = { 'Parent category': 'category-parent-filter' };
}

export default new CategoryListPage();
