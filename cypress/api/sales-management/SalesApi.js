// Sells plants and reads or deletes sales for a test.
import { asAdmin } from '../common/ApiSession';
import { idOf, rememberId } from '../../../utils/scenarioData';

class SalesApi {
  sell(plantName, quantity) {
    return asAdmin('POST', () => '/api/admin/sales', () => ({ plantId: idOf('plant', plantName), quantity: Number(quantity) }))
      .then((sale) => { rememberId('sale', plantName, sale.id); return sale; });
  }

  deleteSale(saleId) {
    return asAdmin('DELETE', () => `/api/admin/sales/${saleId}`);
  }

  salesOf(plantName) {
    return asAdmin('GET', () => `/api/admin/sales?size=100&search=${encodeURIComponent(plantName)}`).then((page) => page.content);
  }
}

export default new SalesApi();
