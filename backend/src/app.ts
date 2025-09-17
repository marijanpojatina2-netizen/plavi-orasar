import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import sectors from './routes/sectors.js';
import orders from './routes/orders.js';
import exportCsv from './routes/export.js';

dotenv.config();

const app = express();
app.use(cors());
app.use(express.json());

app.get('/', (_req,res)=>res.json({ ok:true, name:'plavi-orasar-api' }));
app.use('/api/sectors', sectors);
app.use('/api/orders', orders);
app.use('/api/export', exportCsv);

const PORT = process.env.PORT || 4000;
app.listen(PORT, ()=> console.log(`API listening on :${PORT}`));
