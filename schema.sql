-- Run this script in the dedicated Neon database before enabling the Cloudflare Pages Functions API.
CREATE TABLE IF NOT EXISTS enquiries (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  email VARCHAR(254),
  interest VARCHAR(80) NOT NULL,
  property_type VARCHAR(50),
  location VARCHAR(120),
  budget VARCHAR(80),
  details VARCHAR(1000),
  consent_at TIMESTAMPTZ NOT NULL,
  source VARCHAR(40) NOT NULL DEFAULT 'homepage',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS enquiries_created_at_idx ON enquiries (created_at DESC);
ALTER TABLE enquiries ADD COLUMN IF NOT EXISTS email VARCHAR(254);
ALTER TABLE enquiries ADD COLUMN IF NOT EXISTS property_type VARCHAR(50);

CREATE TABLE IF NOT EXISTS properties (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug VARCHAR(180) UNIQUE NOT NULL,
  title VARCHAR(180) NOT NULL,
  property_type VARCHAR(50) NOT NULL CHECK (property_type IN ('Plot / Land','House','Flat / Apartment','Commercial property','Other')),
  locality VARCHAR(120),
  district VARCHAR(120),
  state VARCHAR(120),
  asking_price NUMERIC(16,2) CHECK (asking_price IS NULL OR asking_price >= 0),
  area_value NUMERIC(16,3) CHECK (area_value IS NULL OR area_value >= 0),
  area_unit VARCHAR(20),
  summary VARCHAR(300),
  description VARCHAR(3000),
  photo_url TEXT,
  photo_alt VARCHAR(250),
  is_active BOOLEAN NOT NULL DEFAULT FALSE,
  admin_approved BOOLEAN NOT NULL DEFAULT FALSE,
  featured BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (photo_url IS NULL OR photo_url LIKE 'https://%')
);
CREATE INDEX IF NOT EXISTS properties_public_listing_idx ON properties (is_active, admin_approved, featured, created_at DESC);
CREATE INDEX IF NOT EXISTS properties_location_idx ON properties (district, locality);
-- No sample or dummy properties are inserted. New records stay unpublished until explicitly approved and activated.

ALTER TABLE properties ADD COLUMN IF NOT EXISTS city VARCHAR(120);
ALTER TABLE properties ADD COLUMN IF NOT EXISTS pin_code VARCHAR(12);
ALTER TABLE properties ADD COLUMN IF NOT EXISTS general_location VARCHAR(220);
ALTER TABLE properties ADD COLUMN IF NOT EXISTS availability_status VARCHAR(32) NOT NULL DEFAULT 'Available' CHECK (availability_status IN ('Available','Under Discussion','Reserved','Sold'));
ALTER TABLE properties ADD COLUMN IF NOT EXISTS boundaries TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS additional_charges TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS seller_information TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS verification_status VARCHAR(32) NOT NULL DEFAULT 'Seller-provided' CHECK (verification_status IN ('Seller-provided','Document-reviewed','Independently verified'));
ALTER TABLE properties ADD COLUMN IF NOT EXISTS verification_scope TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS verified_at DATE;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS rera_project_number VARCHAR(100);
ALTER TABLE properties ADD COLUMN IF NOT EXISTS rera_agent_number VARCHAR(100);
ALTER TABLE properties ADD COLUMN IF NOT EXISTS approvals_information TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS map_url TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS photos JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS documents JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS listing_source VARCHAR(300);
ALTER TABLE properties ADD COLUMN IF NOT EXISTS source_authority_notes TEXT;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS archived_at TIMESTAMPTZ;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS last_verified_at TIMESTAMPTZ;
CREATE INDEX IF NOT EXISTS properties_public_filters_idx ON properties (district, city, locality, pin_code, property_type, availability_status, asking_price);

ALTER TABLE enquiries ADD COLUMN IF NOT EXISTS handled_at TIMESTAMPTZ;

-- Admin accounts (also created automatically on first sign-in/use)
CREATE TABLE IF NOT EXISTS users (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email VARCHAR(254) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  role VARCHAR(10) NOT NULL CHECK (role IN ('admin','broker','owner')),
  password_hash TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_login_at TIMESTAMPTZ
);
ALTER TABLE users ADD COLUMN IF NOT EXISTS auth_version INTEGER NOT NULL DEFAULT 0;
ALTER TABLE properties ADD COLUMN IF NOT EXISTS owner_user_id BIGINT;

-- Global, privacy-preserving throttle for public enquiry submissions.
CREATE TABLE IF NOT EXISTS enquiry_rate_limits (
  ip_hash CHAR(64) PRIMARY KEY,
  window_started_at TIMESTAMPTZ NOT NULL,
  request_count INTEGER NOT NULL CHECK (request_count > 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS enquiry_rate_limits_updated_idx ON enquiry_rate_limits (updated_at);

-- Audit trail for property moderation and administrative writes.
CREATE TABLE IF NOT EXISTS admin_audit_log (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  action VARCHAR(40) NOT NULL,
  property_slug VARCHAR(180) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS admin_audit_log_slug_idx ON admin_audit_log (property_slug, created_at DESC);

-- Uploaded listing photos (also created automatically on first use by ensureSchema).
CREATE TABLE IF NOT EXISTS listing_images (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  property_id BIGINT NOT NULL,
  mime VARCHAR(30) NOT NULL,
  data_b64 TEXT NOT NULL,
  alt VARCHAR(250),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS listing_images_property_idx ON listing_images (property_id);
