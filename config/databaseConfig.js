/**
 * The database the tests reset before every scenario. Used by Node only, never by the browser.
 * To change a value on your own laptop, set the variable in the terminal, for example: set DB_PORT=3307
 */
module.exports = {
  host: process.env.DB_HOST || "localhost",
  port: Number(process.env.DB_PORT || 3306),
  name: process.env.DB_NAME || "qa_training_app_auto",
  user: process.env.DB_USER || "qa_user",
  password: process.env.DB_PASSWORD || "Qa@12345",
};
