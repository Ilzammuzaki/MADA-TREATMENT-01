-- Struktur database produksi MADA TREATMENT (PostgreSQL). Belum terhubung ke website.
-- Uang disimpan dalam rupiah bulat.
CREATE TABLE promoters (
  code        text PRIMARY KEY CHECK (code ~ '^[A-Z0-9]{3,20}$'),
  name        text NOT NULL,
  whatsapp    text NOT NULL,
  disc_type   text CHECK (disc_type IN ('percent','nominal')),  -- NULL = ikut diskon umum
  disc_value  integer CHECK (disc_value >= 0),
  active      boolean NOT NULL DEFAULT true,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE referral_events (          -- kunjungan link dan penggunaan kode
  id          bigserial PRIMARY KEY,
  code        text NOT NULL REFERENCES promoters(code),
  kind        text NOT NULL CHECK (kind IN ('visit','use')),
  session_id  text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (code, kind, session_id)
);

CREATE TABLE services (
  id     text PRIMARY KEY,
  name   text NOT NULL,
  price  integer NOT NULL CHECK (price >= 0),
  active boolean NOT NULL DEFAULT true
);

CREATE TABLE shipping_tariffs (
  max_km numeric(5,2) PRIMARY KEY,
  fee    integer NOT NULL CHECK (fee >= 0)
);

CREATE TABLE settings (                 -- satu baris
  id                boolean PRIMARY KEY DEFAULT true CHECK (id),
  center_lat        double precision,
  center_lng        double precision,
  center_address    text,
  max_km            numeric(5,2) NOT NULL,
  disc_type         text NOT NULL CHECK (disc_type IN ('percent','nominal')),
  disc_value        integer NOT NULL,
  disc_on_shipping  boolean NOT NULL DEFAULT false
);

CREATE TABLE customers (
  id       bigserial PRIMARY KEY,
  name     text NOT NULL,
  whatsapp text NOT NULL UNIQUE
);

CREATE TABLE orders (
  id             text PRIMARY KEY,
  customer_id    bigint NOT NULL REFERENCES customers(id),
  service_id     text NOT NULL REFERENCES services(id),
  scheduled_at   timestamptz NOT NULL,
  address        text NOT NULL,
  lat            double precision,
  lng            double precision,
  distance_km    numeric(6,2) NOT NULL,   -- hitung ulang di server
  duration_min   integer NOT NULL,
  price          integer NOT NULL,        -- harga saat dipesan
  discount       integer NOT NULL DEFAULT 0,
  shipping_fee   integer NOT NULL,
  total          integer NOT NULL,
  referral_code  text REFERENCES promoters(code),
  status         text NOT NULL DEFAULT 'Baru' CHECK (status IN ('Baru','Selesai','Batal')),
  created_at     timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX orders_referral_idx ON orders (referral_code);
