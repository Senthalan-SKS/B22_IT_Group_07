// Runs in Node (called through cy.task), never in the browser.
const mysql = require('mysql2/promise');
const databaseConfig = require('../config/databaseConfig');

const LOCAL_HOSTS = ['localhost', '127.0.0.1', '::1'];

/** The tests delete all data, so they only ever run on a local database whose name ends in "_auto". */
function assertSafe({ host, name }) {
  if (!LOCAL_HOSTS.includes(host) || !name.endsWith('_auto')) {
    throw new Error(`Refusing to reset "${name}" on "${host}". `
      + 'The tests erase all data, so the database must be local and its name must end in "_auto".');
  }
}

async function withConnection(work) {
  const { host, port, name, user, password } = databaseConfig;
  assertSafe(databaseConfig);
  const connection = await mysql.createConnection({ host, port, database: name, user, password, timezone: 'Z' });
  try {
    return await work(connection);
  } finally {
    await connection.end();
  }
}

/** Back to the first-start state: no categories, plants or sales, only the two default accounts, IDs from 1. */
async function reset() {
  await withConnection(async (db) => {
    await db.query('SET FOREIGN_KEY_CHECKS = 0');
    for (const table of ['sales', 'plants', 'categories', 'revoked_tokens']) {
      await db.query(`TRUNCATE TABLE ${table}`);
    }
    await db.query('SET FOREIGN_KEY_CHECKS = 1');
    await db.query('DELETE FROM users WHERE username NOT IN (?, ?)', ['admin', 'user']);
    await db.query("UPDATE users SET status = 'ACTIVE'");
  });
  return null;
}

/** The API always uses the current time, so tests that need an older sale change its date here (UTC). */
async function setSaleDate(saleId, soldAt) {
  await withConnection((db) => db.query('UPDATE sales SET sold_at = ? WHERE id = ?', [soldAt, saleId]));
  return null;
}

/** Gives an existing purchase to another client. */
async function setSaleCustomer(saleId, username) {
  await withConnection((db) =>
    db.query('UPDATE sales SET customer_id = (SELECT id FROM users WHERE username = ?) WHERE id = ?', [username, saleId]));
  return null;
}

async function setRegisteredDate(username, registeredAt) {
  await withConnection((db) =>
    db.query('UPDATE users SET created_at = ? WHERE username = ?', [registeredAt, username]));
  return null;
}

module.exports = { reset, setSaleDate, setSaleCustomer, setRegisteredDate };
