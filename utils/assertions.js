// Small comparison helpers used by the steps.

/** "Ferns, Herbs" -> ["Ferns", "Herbs"]; "" -> [] */
export const splitList = (text) => (text === '' ? [] : text.split(',').map((item) => item.trim()));

/** Checks only what the feature file mentions. Lists must match in length and order. */
export function expectToInclude(actual, expected, path) {
  if (Array.isArray(expected)) {
    expect(actual, path).to.be.an('array').and.have.length(expected.length);
    expected.forEach((item, index) => expectToInclude(actual[index], item, `${path}[${index}]`));
  } else if (expected !== null && typeof expected === 'object') {
    expect(actual, path).to.be.an('object');
    Object.entries(expected).forEach(([key, value]) => expectToInclude(actual[key], value, `${path}.${key}`));
  } else {
    expect(actual === undefined ? null : actual, path).to.eq(expected);
  }
}

export function expectListOrder(values, direction, label) {
  const comparable = values.map((value) => (typeof value === 'string' ? value.toLowerCase() : value));
  expect(comparable.length, `number of ${label} values`).to.be.greaterThan(1);
  for (let i = 1; i < comparable.length; i += 1) {
    const inOrder = direction === 'ascending' ? comparable[i - 1] <= comparable[i] : comparable[i - 1] >= comparable[i];
    expect(inOrder, `${label}: "${values[i - 1]}" before "${values[i]}" (${direction})`).to.eq(true);
  }
}

export const COLOURS = {
  red: 'rgb(220, 53, 69)',
  green: 'rgb(25, 135, 84)',
  grey: 'rgb(108, 117, 125)',
  orange: 'rgb(253, 126, 20)',
};
