import { Router } from 'express';
import { pool } from '../db.js';

const router = Router();

router.get('/csv', async (_req, res) => {
  const { rows } = await pool.query(`
    SELECT o.order_no, o.created_at as date, s.name as sector, o.qty, o.total_eur as total_eur,
           o.customer_type,
           COALESCE(oc.person_name, oc.company_name) as name_or_company,
           oc.email, oc.oib, o.status
    FROM orders o
    LEFT JOIN order_customers oc ON oc.order_id=o.id
    JOIN sectors s ON s.id=o.sector_id
    ORDER BY o.id DESC
  `);
  const header = 'order_no,date,sector,qty,total_eur,customer_type,name_or_company,email,oib,status\n';
  const lines = rows.map(r => [r.order_no, new Date(r.date).toISOString(), r.sector, r.qty, r.total_eur, r.customer_type, r.name_or_company||'', r.email||'', r.oib||'', r.status].join(','));
  res.setHeader('Content-Type', 'text/csv');
  res.send(header + lines.join('\n'));
});

export default router;
