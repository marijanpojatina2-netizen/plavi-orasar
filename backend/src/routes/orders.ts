import { Router } from 'express';
import { withTx, pool } from '../db.js';
import { renderEmail, sendDonationEmail } from '../email.js';

const router = Router();

function fmt7(n:number){ return n.toString().padStart(7,'0'); }

router.post('/', async (req, res) => {
  const { sectorId, qty } = req.body as { sectorId:number; qty:number };
  if (!sectorId || !qty || qty<1 || qty>10) return res.status(400).json({error:'Invalid input'});

  try {
    const result = await withTx(async (c)=>{
      const sR = await c.query('SELECT id, initial_quota, sold_count, hold_count, price_eur, name FROM sectors WHERE id=$1 FOR UPDATE', [sectorId]);
      if (sR.rowCount===0) throw new Error('Sector not found');
      const s = sR.rows[0];
      const available = s.initial_quota - s.sold_count - s.hold_count;
      if (available < qty) throw new Error('Not enough availability');

      const orderNoRes = await c.query('SELECT nextval(\'order_no_seq\') as n');
      const orderNo = fmt7(Number(orderNoRes.rows[0].n));
      const total = Number(s.price_eur) * qty;

      const oR = await c.query(
        'INSERT INTO orders(order_no, sector_id, qty, total_eur, customer_type, status, hold_expires_at) VALUES($1,$2,$3,$4,$5,$6, NOW()+ interval \'10 minutes\') RETURNING id, order_no',
        [orderNo, sectorId, qty, total, 'PRIVATE', 'HOLD']
      );
      await c.query('UPDATE sectors SET hold_count=hold_count+$1 WHERE id=$2', [qty, sectorId]);
      return { id:oR.rows[0].id, orderNo, sectorName:s.name, total, qty };
    });
    res.status(201).json(result);
  } catch (e:any) {
    res.status(400).json({ error: e.message });
  }
});

router.put('/:id/customer', async (req, res) => {
  const orderId = Number(req.params.id);
  const { customerType, fullName, companyName, address, email, oib } = req.body;
  if (!orderId || !email || !address || !oib) return res.status(400).json({error:'Missing fields'});

  await withTx(async (c)=>{
    const oR = await c.query('SELECT id,status FROM orders WHERE id=$1', [orderId]);
    if (oR.rowCount===0) throw new Error('Order not found');
    await c.query('UPDATE orders SET customer_type=$1 WHERE id=$2', [customerType||'PRIVATE', orderId]);
    await c.query('INSERT INTO order_customers(order_id, person_name, company_name, address, email, oib) VALUES($1,$2,$3,$4,$5,$6) ON CONFLICT (order_id) DO UPDATE SET person_name=$2, company_name=$3, address=$4, email=$5, oib=$6',
      [orderId, fullName||null, companyName||null, address, email, oib]);
  });

  res.json({ ok:true });
});

router.post('/:id/send-email', async (req, res) => {
  const orderId = Number(req.params.id);
  try {
    const data = await withTx(async (c)=>{
      const o = await c.query('SELECT o.id,o.order_no,o.qty,o.total_eur,o.sector_id,s.name as sector_name FROM orders o JOIN sectors s ON s.id=o.sector_id WHERE o.id=$1 FOR UPDATE', [orderId]);
      if (o.rowCount===0) throw new Error('Order not found');
      const oc = await c.query('SELECT * FROM order_customers WHERE order_id=$1', [orderId]);
      if (oc.rowCount===0) throw new Error('Missing customer');
      const to = oc.rows[0].email as string;
      const fullNameOrCompany = (oc.rows[0].person_name || oc.rows[0].company_name) as string;
      const html = renderEmail({ orderNo:o.rows[0].order_no, fullNameOrCompany, sector:o.rows[0].sector_name, qty:o.rows[0].qty, total: String(o.rows[0].total_eur) });

      await c.query('UPDATE orders SET status=\'SENT\', emailed_at=NOW() WHERE id=$1', [orderId]);
      await c.query('UPDATE sectors SET hold_count=hold_count-$1, sold_count=sold_count+$1 WHERE id=$2', [o.rows[0].qty, o.rows[0].sector_id]);

      return { to, subject: `Donacija za Plavi Orašar – uplatni podaci (Narudžba #${o.rows[0].order_no})`, html, orderNo:o.rows[0].order_no };
    });

    const info = await sendDonationEmail(data.to, data.subject, data.html);
    await pool.query('INSERT INTO email_log(order_id, to_email, subject, body, smtp_status) VALUES($1,$2,$3,$4,$5)', [orderId, data.to, data.subject, data.html, JSON.stringify(info)]);
    res.json({ ok:true });
  } catch (e:any) {
    res.status(400).json({ error: e.message });
  }
});

router.post('/:id/remind', async (req, res) => {
  const orderId = Number(req.params.id);
  try {
    const o = await pool.query('SELECT o.id,o.order_no,o.qty,o.total_eur,o.sector_id,s.name as sector_name FROM orders o JOIN sectors s ON s.id=o.sector_id WHERE o.id=$1', [orderId]);
    if (o.rowCount===0) throw new Error('Order not found');
    const oc = await pool.query('SELECT * FROM order_customers WHERE order_id=$1', [orderId]);
    if (oc.rowCount===0) throw new Error('Missing customer');
    const to = oc.rows[0].email as string;
    const fullNameOrCompany = (oc.rows[0].person_name || oc.rows[0].company_name) as string;
    const html = renderEmail({ orderNo:o.rows[0].order_no, fullNameOrCompany, sector:o.rows[0].sector_name, qty:o.rows[0].qty, total: String(o.rows[0].total_eur) });
    const info = await sendDonationEmail(to, `Podsjetnik – Donacija za Plavi Orašar (Narudžba #${o.rows[0].order_no})`, html);
    await pool.query('INSERT INTO email_log(order_id, to_email, subject, body, smtp_status) VALUES($1,$2,$3,$4,$5)', [orderId, to, 'REMINDER', html, JSON.stringify(info)]);
    res.json({ ok:true });
  } catch (e:any) {
    res.status(400).json({ error: e.message });
  }
});

router.post('/:id/cancel', async (req, res) => {
  const orderId = Number(req.params.id);
  try {
    await withTx(async (c)=>{
      const o = await c.query('SELECT id, qty, sector_id, status FROM orders WHERE id=$1 FOR UPDATE', [orderId]);
      if (o.rowCount===0) throw new Error('Order not found');
      const { qty, sector_id, status } = o.rows[0];
      if (status==='CANCELLED') return;
      if (status==='HOLD') {
        await c.query('UPDATE sectors SET hold_count=hold_count-$1 WHERE id=$2', [qty, sector_id]);
      } else if (status==='SENT') {
        await c.query('UPDATE sectors SET sold_count=sold_count-$1 WHERE id=$2', [qty, sector_id]);
      }
      await c.query('UPDATE orders SET status=\'CANCELLED\' WHERE id=$1', [orderId]);
    });
    res.json({ ok:true });
  } catch (e:any) {
    res.status(400).json({ error: e.message });
  }
});

router.get('/', async (_req, res) => {
  const { rows } = await pool.query('SELECT id,order_no,sector_id,qty,total_eur,customer_type,status,created_at FROM orders ORDER BY id DESC');
  res.json(rows);
});

export default router;
