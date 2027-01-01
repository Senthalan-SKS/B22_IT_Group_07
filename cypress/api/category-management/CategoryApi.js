// Creates categories for a test.
import { asAdmin } from '../common/ApiSession';
import { idOf, rememberId } from '../../../utils/scenarioData';

class CategoryApi {
  /** parentName empty = main category. "Outdoor > Ferns" can be used later to name a sub-category exactly. */
  createCategory(name, parentName) {
    const body = () => ({ name, parentId: parentName ? idOf('category', parentName) : null });
    return asAdmin('POST', () => '/api/admin/categories', body).then((category) => {
      rememberId('category', name, category.id);
      if (parentName) rememberId('category', `${parentName} > ${name}`, category.id);
    });
  }
}

export default new CategoryApi();
