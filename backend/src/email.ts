import nodemailer from 'nodemailer';
import dotenv from 'dotenv';
dotenv.config();

export const transporter = nodemailer.createTransport({
  host: process.env.SMTP_HOST,
  port: Number(process.env.SMTP_PORT || 587),
  secure: String(process.env.SMTP_SECURE||'false') === 'true',
  auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS }
});

export async function sendDonationEmail(to: string, subject: string, body: string) {
  const from = process.env.SMTP_FROM || 'info@kkdinamo.hr';
  const info = await transporter.sendMail({ from, to, subject, html: body });
  return info;
}

export function renderEmail(params: {
  orderNo: string; fullNameOrCompany: string; sector: string; qty: number; total: string;
}) {
  const { orderNo, fullNameOrCompany, sector, qty, total } = params;
  return `
  <p>Poštovani/a ${fullNameOrCompany},</p>
  <p>zahvaljujemo na odluci da podržite KK Dinamo i projekt <b>Plavi Orašar</b>.</p>
  <p><b>Sektor:</b> ${sector}<br/>
     <b>Broj karata:</b> ${qty}<br/>
     <b>Ukupan iznos:</b> ${total} €</p>
  <p><b>Podaci za uplatu:</b><br/>
     IBAN: HR5823600001101579632<br/>
     Primatelj: Košarkaški klub Dinamo Zagreb<br/>
     Model: 0<br/>
     Poziv na broj: ${orderNo}<br/>
     Opis plaćanja: Donacija za Plavi Orašar
  </p>
  <p>Nakon zaprimljene uplate kontaktirat ćemo Vas radi dostave fizičkih ulaznica.</p>
  <p>Hvala na podršci!<br/>KK Dinamo Zagreb</p>
  `;
}
