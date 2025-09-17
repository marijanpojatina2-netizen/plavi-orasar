import fs from 'fs';
import path from 'path';
import { pool } from './db.js';

async function run() {
  const sqlPath = path.resolve(process.cwd(), 'sql', 'schema.sql');
  const sql = fs.readFileSync(sqlPath, 'utf-8');
  console.log('Running schema.sql ...');
  await pool.query(sql);
  console.log('Done.');
  process.exit(0);
}

run().catch(e=>{ console.error(e); process.exit(1); });
