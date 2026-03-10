-- ASU Watch data storage migration
-- Run in Supabase SQL Editor

BEGIN;

-- Ensure UUID helpers are available.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Keep updated_at current on updates.
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 1) Registered ASU watch devices per user
CREATE TABLE IF NOT EXISTS asu_watch_devices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  bluetooth_device_id TEXT NOT NULL,
  device_name TEXT NOT NULL,
  device_type TEXT NOT NULL DEFAULT 'ASU Watch',
  vendor TEXT NOT NULL DEFAULT 'ASU',
  is_connected BOOLEAN NOT NULL DEFAULT true,
  battery_percent INTEGER,
  rssi INTEGER,
  last_sync TIMESTAMPTZ,
  meta JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT asu_watch_devices_battery_chk
    CHECK (battery_percent IS NULL OR (battery_percent >= 0 AND battery_percent <= 100)),
  CONSTRAINT asu_watch_devices_user_device_uniq UNIQUE (user_id, bluetooth_device_id)
);

CREATE INDEX IF NOT EXISTS idx_asu_watch_devices_user
  ON asu_watch_devices(user_id);

CREATE INDEX IF NOT EXISTS idx_asu_watch_devices_last_sync
  ON asu_watch_devices(last_sync DESC);

DROP TRIGGER IF EXISTS update_asu_watch_devices_updated_at ON asu_watch_devices;
CREATE TRIGGER update_asu_watch_devices_updated_at
BEFORE UPDATE ON asu_watch_devices
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 2) Time-series ASU watch health samples
CREATE TABLE IF NOT EXISTS asu_watch_health_data (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  device_id UUID NOT NULL REFERENCES asu_watch_devices(id) ON DELETE CASCADE,
  sampled_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  steps INTEGER,
  heart_rate NUMERIC(6,2),
  sleep_hours NUMERIC(6,2),
  calories NUMERIC(8,2),
  spo2 NUMERIC(5,2),
  stress_score NUMERIC(6,2),
  battery_percent INTEGER,
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT asu_watch_health_data_steps_chk CHECK (steps IS NULL OR steps >= 0),
  CONSTRAINT asu_watch_health_data_battery_chk
    CHECK (battery_percent IS NULL OR (battery_percent >= 0 AND battery_percent <= 100))
);

CREATE INDEX IF NOT EXISTS idx_asu_watch_health_data_user_sampled
  ON asu_watch_health_data(user_id, sampled_at DESC);

CREATE INDEX IF NOT EXISTS idx_asu_watch_health_data_device_sampled
  ON asu_watch_health_data(device_id, sampled_at DESC);

DROP TRIGGER IF EXISTS update_asu_watch_health_data_updated_at ON asu_watch_health_data;
CREATE TRIGGER update_asu_watch_health_data_updated_at
BEFORE UPDATE ON asu_watch_health_data
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 3) RLS for user-owned access
ALTER TABLE asu_watch_devices ENABLE ROW LEVEL SECURITY;
ALTER TABLE asu_watch_health_data ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_devices'
      AND policyname = 'asu_watch_devices_owner_select'
  ) THEN
    CREATE POLICY asu_watch_devices_owner_select
      ON asu_watch_devices FOR SELECT
      USING (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_devices'
      AND policyname = 'asu_watch_devices_owner_insert'
  ) THEN
    CREATE POLICY asu_watch_devices_owner_insert
      ON asu_watch_devices FOR INSERT
      WITH CHECK (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_devices'
      AND policyname = 'asu_watch_devices_owner_update'
  ) THEN
    CREATE POLICY asu_watch_devices_owner_update
      ON asu_watch_devices FOR UPDATE
      USING (user_id = auth.uid()::uuid)
      WITH CHECK (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_devices'
      AND policyname = 'asu_watch_devices_owner_delete'
  ) THEN
    CREATE POLICY asu_watch_devices_owner_delete
      ON asu_watch_devices FOR DELETE
      USING (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_health_data'
      AND policyname = 'asu_watch_health_data_owner_select'
  ) THEN
    CREATE POLICY asu_watch_health_data_owner_select
      ON asu_watch_health_data FOR SELECT
      USING (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_health_data'
      AND policyname = 'asu_watch_health_data_owner_insert'
  ) THEN
    CREATE POLICY asu_watch_health_data_owner_insert
      ON asu_watch_health_data FOR INSERT
      WITH CHECK (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_health_data'
      AND policyname = 'asu_watch_health_data_owner_update'
  ) THEN
    CREATE POLICY asu_watch_health_data_owner_update
      ON asu_watch_health_data FOR UPDATE
      USING (user_id = auth.uid()::uuid)
      WITH CHECK (user_id = auth.uid()::uuid);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = current_schema()
      AND tablename = 'asu_watch_health_data'
      AND policyname = 'asu_watch_health_data_owner_delete'
  ) THEN
    CREATE POLICY asu_watch_health_data_owner_delete
      ON asu_watch_health_data FOR DELETE
      USING (user_id = auth.uid()::uuid);
  END IF;
END$$;

COMMIT;

-- Example upsert device (replace values from app):
-- INSERT INTO asu_watch_devices (user_id, bluetooth_device_id, device_name, battery_percent, rssi, last_sync, meta)
-- VALUES (auth.uid()::uuid, 'AA:BB:CC:DD:01', 'ASU Watch', 92, -55, now(), '{"source":"simulation"}')
-- ON CONFLICT (user_id, bluetooth_device_id)
-- DO UPDATE SET
--   battery_percent = EXCLUDED.battery_percent,
--   rssi = EXCLUDED.rssi,
--   last_sync = EXCLUDED.last_sync,
--   meta = asu_watch_devices.meta || EXCLUDED.meta,
--   updated_at = now();

-- Example insert metrics sample:
-- INSERT INTO asu_watch_health_data (user_id, device_id, sampled_at, steps, heart_rate, sleep_hours, calories, spo2, stress_score, battery_percent, payload)
-- VALUES (auth.uid()::uuid, '<device_uuid>', now(), 7421, 76, 7.2, 536, 98.0, 21.5, 92, '{"source":"simulation"}');
