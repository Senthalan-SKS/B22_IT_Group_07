// npm run check:setup - confirms the app is running on the automation database before you run tests.
const mysql = require('mysql2/promise');
const database = require('../config/databaseConfig');
const { baseUrl } = require('../config/testConfig');

const ok = (text) => console.log('OK    ' + text);
const fail = (text, fix) => { console.log('FAIL  ' + text + '\n      Fix: ' + fix); process.exit(1); };

(async () => {
  ok('Node ' + process.version);
  const { host, port, name, user, password } = database;

  let db;
  try {
    db = await mysql.createConnection({ host, port, database: name, user, password });
    ok('Connected to MySQL database ' + name);
  } catch (error) {
    fail('Cannot open database ' + name + ' (' + error.code + ')', 'start MySQL and run config/setup-database.sql as root');
  }

  try {
    const health = await (await fetch(baseUrl + '/api/health')).json();
    if (!health.success) throw new Error();
    ok('App is running at ' + baseUrl);
  } catch (ignored) {
    await db.end();
    fail('App is not answering at ' + baseUrl, 'start qa-training-app.jar with the command in the README');
  }

  // Ask the app for its user list and compare it with the database the tests will reset.
  const post = (path, body) => fetch(baseUrl + path, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
  }).then((response) => response.json());
  const login = await post('/api/admin/auth/login', {
    username: process.env.CYPRESS_ADMIN_USERNAME || 'admin',
    password: process.env.CYPRESS_ADMIN_PASSWORD || 'Admin@123',
  });
  if (!login.success) { await db.end(); fail('Admin login failed', 'check the admin username and password'); }

  const probe = 'probe_' + String(Date.now()).slice(-8);
  let sameDatabase = false;
  try {
    await db.query("INSERT INTO categories (name, parent_id, created_at) VALUES (?, NULL, NOW())", [probe.slice(-10)]);
    const list = await (await fetch(baseUrl + '/api/admin/categories?search=' + probe.slice(-10), {
      headers: { Authorization: 'Bearer ' + login.data.token },
    })).json();
    sameDatabase = list.data.totalElements === 1;
  } catch (ignored) {
    sameDatabase = false; // the tables do not exist yet: the app has never started on this database
  }
  await db.query('DELETE FROM categories WHERE name = ?', [probe.slice(-10)]).catch(() => {});
  await db.end();
  if (!sameDatabase) {
    fail('The app is running on a different database', 'stop it and start it again with the --spring.datasource.url option in the README');
  }
  ok('App and tests use the same database');
  console.log('\nReady. Try: npx cypress run --browser chrome --expose "tags=@UI_M01_001"');
})();
