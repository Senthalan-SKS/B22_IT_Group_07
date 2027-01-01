// Shared by the pages with a form: filling fields, reading the red messages, saving.
import BasePage from './BasePage';

export default class FormPage extends BasePage {
  // field name on screen -> { input, error, type }
  fields = {};
  submitId = '';
  cancelId = '';

  input(name) {
    return this.byTestId(this.fields[name].input);
  }

  error(name) {
    return this.byTestId(this.fields[name].error);
  }

  /** An empty value clears the field. */
  fill(name, value) {
    if (this.fields[name].type === 'select') {
      if (value === '') this.input(name).select('');
      else this.input(name).find('option').contains(value).then(($option) => this.input(name).select($option.val()));
      return;
    }
    this.input(name).clear();
    if (value !== '') this.input(name).type(value);
  }

  options(name) {
    return this.input(name).find('option');
  }

  submitButton() {
    return this.byTestId(this.submitId);
  }

  submit() {
    this.submitButton().click();
  }

  cancel() {
    this.byTestId(this.cancelId).click();
  }
}
