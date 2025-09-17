import { Router } from 'express';
import { pool } from '../db.js';

const router = Router();

router.get('/', async (_req, res) => {
  const { rows } = await pool.query('SELECT id,name,price_eur,initial_quota,sold_count,hold_count FROM sectors ORDER BY id');
  const out = rows.map((s:any)=>({
    ...s,
    available: s.initial_quota - s.sold_count - s.hold_count
  }));
  res.json(out);
});

export default router;
