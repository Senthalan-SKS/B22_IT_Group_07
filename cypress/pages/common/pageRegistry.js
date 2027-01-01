// Finds a list or form page by the name used in the feature files, such as "Plants" or "Sell Plant".
import categoryListPage from '../category-management/CategoryListPage';
import categoryFormPage from '../category-management/CategoryFormPage';
import plantListPage from '../plant-management/PlantListPage';
import plantFormPage from '../plant-management/PlantFormPage';
import salesListPage from '../sales-management/SalesListPage';
import sellPlantPage from '../sales-management/SellPlantPage';
import usersPage from '../user-management-dashboard/UsersPage';
import catalogPage from '../plant-catalog/CatalogPage';
import buyPlantPage from '../plant-catalog/BuyPlantPage';
import purchasesPage from '../plant-catalog/PurchasesPage';

const lists = {
  Categories: categoryListPage,
  Plants: plantListPage,
  Sales: salesListPage,
  Users: usersPage,
  Catalog: catalogPage,
  'My Purchases': purchasesPage,
};

const forms = {
  Category: categoryFormPage,
  Plant: plantFormPage,
  'Sell Plant': sellPlantPage,
  'Buy Plant': buyPlantPage,
};

const find = (group, name) => {
  if (!group[name]) throw new Error(`Unknown page "${name}". Use one of: ${Object.keys(group).join(', ')}`);
  return group[name];
};

export const listPage = (name) => find(lists, name);
export const formPage = (name) => find(forms, name);
