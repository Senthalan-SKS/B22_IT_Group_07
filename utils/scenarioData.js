// Data shared by the steps of ONE scenario. Cleared before each scenario (see hooks.js in cypress/e2e/common).
export const scenario = {};

export function resetScenario() {
  Object.keys(scenario).forEach((key) => delete scenario[key]);
  Object.assign(scenario, { ids: {}, tokens: {}, passwords: {}, responses: [], noted: {} });
}

/** Remembers the database ID of a record so feature files can write {plant:Peace Lily}. */
export function rememberId(type, name, id) {
  scenario.ids[`${type}:${name}`] = id;
}

export function idOf(type, name) {
  const id = scenario.ids[`${type}:${name}`];
  if (id === undefined) throw new Error(`No ${type} called "${name}" was created in this scenario`);
  return id;
}

/** Replaces {plant:...}, {category:...}, {user:...} and {sale:...} with the real ID. */
export function resolveIds(text) {
  return text.replace(/\{(plant|category|user|sale):([^}]+)\}/g, (match, type, name) => String(idOf(type, name)));
}
