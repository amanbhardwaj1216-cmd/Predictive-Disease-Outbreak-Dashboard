-- ============================================================================
-- Predictive Disease Outbreak Dashboard — Supabase Schema
-- Run this in your Supabase SQL Editor (Dashboard → SQL → New Query)
-- ============================================================================

-- ─── 1. Users Profile Table ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT DEFAULT '',
    role TEXT DEFAULT 'viewer' CHECK (role IN ('admin', 'health_official', 'data_entry', 'viewer')),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- ─── 2. Hospital Data ───────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.hospital_data (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    cases_count INTEGER NOT NULL DEFAULT 0,
    symptoms TEXT NOT NULL DEFAULT '',
    location_lat DOUBLE PRECISION NOT NULL,
    location_lng DOUBLE PRECISION NOT NULL,
    location_name TEXT NOT NULL DEFAULT '',
    date TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- ─── 3. Water Quality ───────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.water_quality (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    ph DOUBLE PRECISION NOT NULL CHECK (ph >= 0 AND ph <= 14),
    turbidity DOUBLE PRECISION NOT NULL CHECK (turbidity >= 0),
    bacteria_level DOUBLE PRECISION NOT NULL CHECK (bacteria_level >= 0),
    location_lat DOUBLE PRECISION NOT NULL,
    location_lng DOUBLE PRECISION NOT NULL,
    location_name TEXT NOT NULL DEFAULT '',
    date TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- ─── 4. Predictions ─────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.predictions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    risk_level TEXT NOT NULL CHECK (risk_level IN ('Low', 'Medium', 'High')),
    probability DOUBLE PRECISION NOT NULL CHECK (probability >= 0 AND probability <= 1),
    predicted_cases INTEGER NOT NULL DEFAULT 0,
    prediction_time TIMESTAMPTZ NOT NULL DEFAULT now(),
    valid_until TIMESTAMPTZ NOT NULL,
    location_name TEXT DEFAULT 'All Regions',
    factors JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- ─── 5. Alerts ──────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alert_type TEXT NOT NULL DEFAULT 'system',
    severity TEXT NOT NULL CHECK (severity IN ('Low', 'Medium', 'High')),
    message TEXT NOT NULL DEFAULT '',
    location_name TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- ─── 6. Indexes ─────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_hospital_date ON public.hospital_data(date DESC);
CREATE INDEX IF NOT EXISTS idx_hospital_location ON public.hospital_data(location_name);
CREATE INDEX IF NOT EXISTS idx_water_date ON public.water_quality(date DESC);
CREATE INDEX IF NOT EXISTS idx_water_location ON public.water_quality(location_name);
CREATE INDEX IF NOT EXISTS idx_predictions_created ON public.predictions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_alerts_unread ON public.alerts(is_read) WHERE is_read = FALSE;

-- ─── 7. Row Level Security (RLS) ───────────────────────────────────────────

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hospital_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.water_quality ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.predictions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alerts ENABLE ROW LEVEL SECURITY;

-- Users: can read own profile
CREATE POLICY "Users can read own profile"
    ON public.users FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (auth.uid() = id);

-- Hospital data: authenticated users can read all, insert own
CREATE POLICY "Authenticated users can read hospital data"
    ON public.hospital_data FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Authenticated users can insert hospital data"
    ON public.hospital_data FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- Water quality: authenticated users can read all, insert own
CREATE POLICY "Authenticated users can read water data"
    ON public.water_quality FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Authenticated users can insert water data"
    ON public.water_quality FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- Predictions: all authenticated can read, insert own
CREATE POLICY "Authenticated users can read predictions"
    ON public.predictions FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Authenticated users can insert predictions"
    ON public.predictions FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- Alerts: all authenticated can read, service role inserts
CREATE POLICY "Authenticated users can read alerts"
    ON public.alerts FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Authenticated users can update alerts"
    ON public.alerts FOR UPDATE
    TO authenticated
    USING (true);

-- Allow service role full access (for the backend)
CREATE POLICY "Service role full access to hospital_data"
    ON public.hospital_data FOR ALL
    TO service_role
    USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access to water_quality"
    ON public.water_quality FOR ALL
    TO service_role
    USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access to predictions"
    ON public.predictions FOR ALL
    TO service_role
    USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access to alerts"
    ON public.alerts FOR ALL
    TO service_role
    USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access to users"
    ON public.users FOR ALL
    TO service_role
    USING (true) WITH CHECK (true);
