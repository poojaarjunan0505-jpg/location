const mysql = require('mysql2/promise');

const host = process.env.DB_HOST || '127.0.0.1';
const isLocal = host === '127.0.0.1' || host === 'localhost';

const pool = mysql.createPool({
  host,
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'gps_track',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  // Required for local MySQL 8 caching_sha2_password over non-TLS localhost
  allowPublicKeyRetrieval:
    process.env.DB_ALLOW_PUBLIC_KEY_RETRIEVAL === 'true' || isLocal,
});

module.exports = pool;
