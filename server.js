// Entry point. Start the app with:  npm start
require('dotenv').config(); // loads .env BEFORE anything else reads process.env
const app = require('./src/app');
const { pool } = require('./src/db');

const PORT = Number(process.env.PORT) || 3000;
// 127.0.0.1 = only this computer can open the app (important: Phase 1 has no login).
const HOST = process.env.HOST || '127.0.0.1';

const server = app.listen(PORT, HOST, async () => {
  console.log(`ClauseGuard is running at http://localhost:${PORT}`);
  try {
    await pool.query('SELECT 1');
    console.log('Database: connected.');
  } catch (err) {
    console.error(`Database: NOT connected (${err.code || err.message}).`);
    console.error('Check the DB_ values in your .env file and make sure MySQL is running and "npm run db:init" was done.');
  }
});

server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.error(`Port ${PORT} is already in use. Close the other program or change PORT in .env.`);
  } else {
    console.error('Server error:', err.message);
  }
  process.exit(1);
});
