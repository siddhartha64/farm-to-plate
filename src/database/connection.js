import pg from 'pg';
import dotenv from 'dotenv';

dotenv.config();

const { Pool } = pg;

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

pool.on('error', (err) => {
  console.error('Database error:', err);
});

export const query = async (text, params) => {
  const res = await pool.query(text, params);
  console.log('Executed:', text.substring(0, 50) + '...', 'Rows:', res.rowCount);
  return res;
};

export default pool;
