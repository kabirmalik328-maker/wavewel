-- SQL table for storing Sahha webhooks
-- Run this in your Supabase SQL editor

-- Create webhooks table
CREATE TABLE IF NOT EXISTS sahha_webhooks (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    event_type TEXT NOT NULL,
    external_id TEXT NOT NULL,  -- Sahha profile ID (e.g., "SampleProfile-abc123")
    user_id UUID,  -- Maps to profiles.id (Supabase user UUID)
    signature TEXT NOT NULL,
    payload JSONB NOT NULL,
    processed BOOLEAN DEFAULT FALSE,
    processed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES profiles(id) ON DELETE CASCADE
);

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_webhooks_external_id ON sahha_webhooks(external_id);
CREATE INDEX IF NOT EXISTS idx_webhooks_user_id ON sahha_webhooks(user_id);
CREATE INDEX IF NOT EXISTS idx_webhooks_event_type ON sahha_webhooks(event_type);
CREATE INDEX IF NOT EXISTS idx_webhooks_processed ON sahha_webhooks(processed);
CREATE INDEX IF NOT EXISTS idx_webhooks_created_at ON sahha_webhooks(created_at DESC);

-- Add RLS policies
ALTER TABLE sahha_webhooks ENABLE ROW LEVEL SECURITY;

-- Allow users to read their own webhooks (using user_id)
CREATE POLICY "Users can read own webhooks"
ON sahha_webhooks FOR SELECT
USING (user_id = auth.uid());

-- Allow service role to insert webhooks (for backend webhook endpoint)
CREATE POLICY "Service role can insert webhooks"
ON sahha_webhooks FOR INSERT
WITH CHECK (true);

-- Allow service role to update webhooks
CREATE POLICY "Service role can update webhooks"
ON sahha_webhooks FOR UPDATE
USING (true);

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_sahha_webhooks_updated_at
BEFORE UPDATE ON sahha_webhooks
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
