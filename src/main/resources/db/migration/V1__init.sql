CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE users (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  phone VARCHAR(15) NOT NULL UNIQUE,
  password_hash VARCHAR(100),
  role VARCHAR(20) NOT NULL CHECK (role IN ('CUSTOMER','MECHANIC','ADMIN')),
  language VARCHAR(5) NOT NULL DEFAULT 'en',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE garages (
  id BIGSERIAL PRIMARY KEY,
  owner_id BIGINT REFERENCES users(id),
  name VARCHAR(150) NOT NULL,
  address TEXT NOT NULL,
  city VARCHAR(80),
  phone VARCHAR(15) NOT NULL,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  offers_home_service BOOLEAN NOT NULL DEFAULT FALSE,
  active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE customers (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  phone VARCHAR(15) NOT NULL,
  language VARCHAR(5) NOT NULL DEFAULT 'en',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_customers_phone ON customers(phone);

CREATE TABLE vehicles (
  id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id),
  vehicle_number VARCHAR(20) NOT NULL,
  vehicle_name VARCHAR(120) NOT NULL,
  UNIQUE (vehicle_number)
);

CREATE TABLE parts (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  brand VARCHAR(100),
  compatible_models TEXT,
  price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  stock INT NOT NULL DEFAULT 0,
  gst_rate NUMERIC(4,2) NOT NULL DEFAULT 18.00,
  active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX idx_parts_name_trgm ON parts USING gin (lower(name) gin_trgm_ops);

CREATE TABLE job_cards (
  id BIGSERIAL PRIMARY KEY,
  garage_id BIGINT REFERENCES garages(id),
  customer_id BIGINT NOT NULL REFERENCES customers(id),
  vehicle_id BIGINT NOT NULL REFERENCES vehicles(id),
  status VARCHAR(20) NOT NULL DEFAULT 'RECEIVED'
    CHECK (status IN ('RECEIVED','IN_PROGRESS','COMPLETED','DELIVERED')),
  complaint TEXT,
  home_service BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ
);

CREATE TABLE job_items (
  id BIGSERIAL PRIMARY KEY,
  job_card_id BIGINT NOT NULL REFERENCES job_cards(id) ON DELETE CASCADE,
  part_id BIGINT REFERENCES parts(id),
  description VARCHAR(250) NOT NULL,        -- part name or service/labour
  item_type VARCHAR(10) NOT NULL CHECK (item_type IN ('PART','SERVICE')),
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(10,2) NOT NULL,
  gst_rate NUMERIC(4,2) NOT NULL DEFAULT 18.00
);

CREATE TABLE bills (
  id BIGSERIAL PRIMARY KEY,
  job_card_id BIGINT NOT NULL UNIQUE REFERENCES job_cards(id),
  invoice_number VARCHAR(30) NOT NULL UNIQUE,
  subtotal NUMERIC(12,2) NOT NULL,
  gst_total NUMERIC(12,2) NOT NULL,
  grand_total NUMERIC(12,2) NOT NULL,
  payment_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
    CHECK (payment_status IN ('PENDING','PAID','COD_PENDING')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE payments (
  id BIGSERIAL PRIMARY KEY,
  bill_id BIGINT NOT NULL REFERENCES bills(id),
  method VARCHAR(10) NOT NULL CHECK (method IN ('UPI','CARD','NETBANKING','COD','CASH')),
  amount NUMERIC(12,2) NOT NULL,
  gateway_order_id VARCHAR(80),
  gateway_payment_id VARCHAR(80),
  status VARCHAR(15) NOT NULL DEFAULT 'CREATED',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE feedback (
  id BIGSERIAL PRIMARY KEY,
  job_card_id BIGINT NOT NULL UNIQUE REFERENCES job_cards(id),
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE notifications (
  id BIGSERIAL PRIMARY KEY,
  job_card_id BIGINT REFERENCES job_cards(id),
  phone VARCHAR(15) NOT NULL,
  channel VARCHAR(10) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(15) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO parts (name, brand, compatible_models, price, stock, gst_rate) VALUES
 ('Brake Pad Set (Front)', 'Bosch', 'Swift, Baleno, i20', 1450.00, 25, 18),
 ('Brake Disc', 'TVS', 'Activa, Splendor', 780.00, 15, 18),
 ('Engine Oil 10W-30 (1L)', 'Castrol', 'All petrol', 520.00, 80, 18),
 ('Air Filter', 'Mahle', 'Creta, Verna', 410.00, 40, 18),
 ('Oil Filter', 'Bosch', 'Swift, Dzire', 230.00, 60, 18),
 ('Spark Plug', 'NGK', 'Most petrol cars', 190.00, 120, 18),
 ('Clutch Plate', 'Valeo', 'Alto, WagonR', 2100.00, 10, 18),
 ('Battery 12V 35Ah', 'Exide', 'Hatchbacks', 4200.00, 8, 28),
 ('Headlight Bulb H4', 'Philips', 'Universal', 260.00, 70, 18),
 ('Wiper Blade', 'Bosch', 'Universal', 340.00, 50, 18);
