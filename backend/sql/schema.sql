CREATE TABLE IF NOT EXISTS sectors (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  price_eur NUMERIC(10,2) NOT NULL,
  initial_quota INT NOT NULL,
  sold_count INT NOT NULL DEFAULT 0,
  hold_count INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS orders (
  id SERIAL PRIMARY KEY,
  order_no CHAR(7) NOT NULL UNIQUE,
  sector_id INT NOT NULL REFERENCES sectors(id),
  qty INT NOT NULL CHECK (qty > 0 AND qty <= 10),
  total_eur NUMERIC(10,2) NOT NULL,
  customer_type TEXT NOT NULL CHECK (customer_type IN ('PRIVATE','LEGAL')),
  status TEXT NOT NULL CHECK (status IN ('DRAFT','HOLD','SENT','CANCELLED')),
  hold_expires_at TIMESTAMP NULL,
  emailed_at TIMESTAMP NULL,
  created_by TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS order_customers (
  order_id INT PRIMARY KEY REFERENCES orders(id) ON DELETE CASCADE,
  person_name TEXT NULL,
  company_name TEXT NULL,
  address TEXT NOT NULL,
  email TEXT NOT NULL,
  oib TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS email_log (
  id SERIAL PRIMARY KEY,
  order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  to_email TEXT NOT NULL,
  subject TEXT NOT NULL,
  body TEXT NOT NULL,
  smtp_status TEXT NOT NULL,
  sent_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- sekvenca za 7-znamenkaste brojeve
CREATE SEQUENCE IF NOT EXISTS order_no_seq START 1000000;

-- inicijalni sektori (prema specifikaciji)
INSERT INTO sectors (name, price_eur, initial_quota)
VALUES
 ('Centralne lože', 150, 85),
 ('Parket 1–6', 100, 167),
 ('Bočne lože + Parket 7–12', 75, 272),
 ('Balkon', 55, 178)
ON CONFLICT (name) DO NOTHING;
