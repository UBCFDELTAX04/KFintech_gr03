// Legacy router routing to the modular PostgreSQL components in the ./pg subfolder
const pg = require('./pg');

module.exports = {
  dbQuery: pg.dbQuery,
  checkConnection: pg.checkConnection,
  initializeDatabase: pg.initializeDatabase
};
