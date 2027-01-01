import BasePage from '../common/BasePage';

class PlantDetailsPage extends BasePage {
  name() { return this.byTestId('plant-name'); }

  category() { return this.byTestId('plant-category'); }

  price() { return this.byTestId('plant-price'); }

  badge() { return this.byTestId('stock-badge'); }

  buyButton() { return this.byTestId('buy-button'); }

  backToCatalog() { this.byTestId('back-to-catalog').filter(':visible').click(); }
}

export default new PlantDetailsPage();
