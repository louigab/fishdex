-- ============================================
-- FishDex - Supabase Database Schema
-- ============================================

-- Enable PostGIS for geospatial queries
CREATE EXTENSION IF NOT EXISTS postgis;

-- ============================================
-- PROFILES TABLE
-- Extends Supabase auth.users
-- ============================================
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  username TEXT UNIQUE,
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, username, display_name)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'username',
    COALESCE(NEW.raw_user_meta_data->>'display_name', NEW.raw_user_meta_data->>'username')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================
-- FISHING SPOTS TABLE
-- Each pin on the map
-- ============================================
CREATE TABLE public.fishing_spots (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL DEFAULT 'Unnamed Spot',
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  location GEOGRAPHY(POINT, 4326) GENERATED ALWAYS AS (
    ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)::geography
  ) STORED,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Indexes
CREATE INDEX idx_fishing_spots_user ON public.fishing_spots(user_id);
CREATE INDEX idx_fishing_spots_location ON public.fishing_spots USING GIST(location);

-- Enable RLS
ALTER TABLE public.fishing_spots ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own spots"
  ON public.fishing_spots FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create spots"
  ON public.fishing_spots FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own spots"
  ON public.fishing_spots FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own spots"
  ON public.fishing_spots FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- CATCHES TABLE
-- Each fish caught at a spot
-- ============================================
CREATE TABLE public.catches (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  spot_id UUID REFERENCES public.fishing_spots(id) ON DELETE CASCADE NOT NULL,
  species TEXT NOT NULL,
  weight_lbs DOUBLE PRECISION,
  length_inches DOUBLE PRECISION,
  lure TEXT,
  photo_url TEXT,
  
  -- Water conditions
  water_clarity TEXT CHECK (water_clarity IN ('Clear', 'Murky', 'Muddy')),
  water_level TEXT CHECK (water_level IN ('High', 'Normal', 'Low')),
  
  -- Auto-weather (saved at time of catch)
  temperature_f DOUBLE PRECISION,
  wind_speed_mph DOUBLE PRECISION,
  wind_direction TEXT,
  barometric_pressure DOUBLE PRECISION,
  weather_condition TEXT, -- e.g., "Sunny", "Cloudy", "Rain"
  
  notes TEXT,
  caught_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Indexes
CREATE INDEX idx_catches_user ON public.catches(user_id);
CREATE INDEX idx_catches_spot ON public.catches(spot_id);
CREATE INDEX idx_catches_species ON public.catches(species);
CREATE INDEX idx_catches_caught_at ON public.catches(caught_at);
CREATE INDEX idx_catches_lure ON public.catches(lure);

-- Enable RLS
ALTER TABLE public.catches ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own catches"
  ON public.catches FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create catches"
  ON public.catches FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own catches"
  ON public.catches FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own catches"
  ON public.catches FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- VIEWS: Spot Stats (Aggregated)
-- ============================================
CREATE OR REPLACE VIEW public.spot_stats AS
SELECT
  fs.id AS spot_id,
  fs.user_id,
  fs.name AS spot_name,
  fs.latitude,
  fs.longitude,
  COUNT(c.id) AS total_catches,
  MAX(c.weight_lbs) AS biggest_weight,
  (SELECT c2.species FROM public.catches c2 WHERE c2.spot_id = fs.id ORDER BY c2.weight_lbs DESC NULLS LAST LIMIT 1) AS biggest_species,
  (SELECT c3.lure FROM public.catches c3 WHERE c3.spot_id = fs.id GROUP BY c3.lure ORDER BY COUNT(*) DESC LIMIT 1) AS best_lure,
  MAX(c.caught_at) AS last_catch_date
FROM public.fishing_spots fs
LEFT JOIN public.catches c ON c.spot_id = fs.id
GROUP BY fs.id, fs.user_id, fs.name, fs.latitude, fs.longitude;

-- ============================================
-- STORAGE BUCKET for catch photos
-- ============================================
-- Run this in the Supabase Dashboard > Storage:
-- Create bucket: "catch-photos" (public)
-- 
-- Or via SQL:
INSERT INTO storage.buckets (id, name, public)
VALUES ('catch-photos', 'catch-photos', true)
ON CONFLICT (id) DO NOTHING;

-- Storage policies
CREATE POLICY "Users can upload catch photos"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'catch-photos' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can view catch photos"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'catch-photos');

CREATE POLICY "Users can delete own catch photos"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'catch-photos' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- ============================================
-- FUNCTION: Get nearby spots
-- ============================================
CREATE OR REPLACE FUNCTION public.get_nearby_spots(
  user_lat DOUBLE PRECISION,
  user_lng DOUBLE PRECISION,
  radius_miles DOUBLE PRECISION DEFAULT 50
)
RETURNS TABLE (
  id UUID,
  user_id UUID,
  name TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  notes TEXT,
  distance_miles DOUBLE PRECISION,
  total_catches BIGINT,
  created_at TIMESTAMPTZ
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    fs.id,
    fs.user_id,
    fs.name,
    fs.latitude,
    fs.longitude,
    fs.notes,
    ST_Distance(
      fs.location,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography
    ) / 1609.344 AS distance_miles,
    COUNT(c.id) AS total_catches,
    fs.created_at
  FROM public.fishing_spots fs
  LEFT JOIN public.catches c ON c.spot_id = fs.id
  WHERE fs.user_id = auth.uid()
    AND ST_DWithin(
      fs.location,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography,
      radius_miles * 1609.344
    )
  GROUP BY fs.id
  ORDER BY distance_miles;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
