// Creates, reads and changes plants for a test.
import { asAdmin } from '../common/ApiSession';
import { idOf, rememberId } from '../../../utils/scenarioData';

class PlantApi {
  createPlant({ name, category, price, quantity }) {
    return asAdmin('POST', () => '/api/admin/plants', () => ({
      name, price, quantity: Number(quantity), categoryId: idOf('category', category),
    })).then((plant) => rememberId('plant', name, plant.id));
  }

  getPlant(name) {
    return asAdmin('GET', () => `/api/admin/plants/${idOf('plant', name)}`);
  }

  changePrice(name, price) {
    return this.getPlant(name).then((plant) => asAdmin('PUT', () => `/api/admin/plants/${plant.id}`, () => ({
      name: plant.name, categoryId: plant.categoryId, quantity: plant.quantity, price,
    })));
  }
}

export default new PlantApi();
