const fs = require('fs');
const mysql = require('mysql2');
require('dotenv').config();

const sql = fs.readFileSync('db.sql', 'utf8').replace(/^\uFEFF/, '');
const statements = sql
  .split(';')
  .map((statement) => statement.trim())
  .filter(Boolean);

const ignorableCodes = new Set(['ER_DUP_FIELDNAME', 'ER_DUP_KEYNAME']);
const db = mysql.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  multipleStatements: false
});

const run = (index = 0) => {
  if (index >= statements.length) {
    console.log('Database schema and sample data imported successfully');
    return db.end();
  }

  db.query(statements[index], (err) => {
    if (err && !ignorableCodes.has(err.code)) {
      console.error(err.message);
      db.end();
      process.exitCode = 1;
      return;
    }
    run(index + 1);
  });
};

run();
