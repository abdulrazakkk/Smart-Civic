/*
# Create issues table for Smart Civic

1. Purpose
   Replaces localStorage-only issue storage with a shared Supabase table so that
   issues raised by citizens are immediately visible to the admin dashboard, and
   status updates made by admin (e.g. "Resolved") are immediately visible to citizens.

2. New Tables
   - `issues`
     - `id`            bigserial PK (auto-incrementing)
     - `cat`           text — category key (road, water, power, safety, env, other)
     - `cat_label`     text — human-readable category label
     - `priority`      text — urgent | high | medium | low
     - `title`         text — issue title
     - `description`   text — issue description
     - `img_url`       text — base64 data URL of compressed photo (nullable)
     - `votes`         integer — upvote count, default 1
     - `status`        text — open | progress | resolved, default 'open'
     - `user_name`     text — reporter's display name
     - `dept`          text — assigned department (nullable)
     - `eta`           text — estimated repair time (nullable)
     - `lat`           double precision — latitude (nullable)
     - `lng`           double precision — longitude (nullable)
     - `location_name` text — reverse-geocoded city/area name (nullable)
     - `created_at`    timestamptz — default now()
     - `resolved_at`   timestamptz — set when admin marks resolved (nullable)

3. Security
   - RLS enabled on `issues`.
   - All four CRUD policies use `TO anon, authenticated` with `USING (true)` /
     `WITH CHECK (true)` because the data is intentionally public/shared: every
     citizen can see every issue, every citizen can report, and the admin UI
     (client-side gated) handles status updates.  The app uses a custom
     localStorage-based auth, NOT Supabase auth, so the anon key must be able
     to read and write for the frontend to function.

4. Realtime
   - Table added to `supabase_realtime` publication for future realtime subscriptions.
*/

CREATE TABLE IF NOT EXISTS issues (
  id            bigserial PRIMARY KEY,
  cat           text NOT NULL DEFAULT 'other',
  cat_label     text NOT NULL DEFAULT 'Other',
  priority      text NOT NULL DEFAULT 'medium',
  title         text NOT NULL,
  description   text NOT NULL,
  img_url       text,
  votes         integer NOT NULL DEFAULT 1,
  status        text NOT NULL DEFAULT 'open',
  user_name     text NOT NULL DEFAULT 'Anonymous',
  dept          text,
  eta           text,
  lat           double precision,
  lng           double precision,
  location_name text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  resolved_at   timestamptz
);

ALTER TABLE issues ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "anon_select_issues" ON issues;
CREATE POLICY "anon_select_issues"
ON issues FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "anon_insert_issues" ON issues;
CREATE POLICY "anon_insert_issues"
ON issues FOR INSERT
TO anon, authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "anon_update_issues" ON issues;
CREATE POLICY "anon_update_issues"
ON issues FOR UPDATE
TO anon, authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "anon_delete_issues" ON issues;
CREATE POLICY "anon_delete_issues"
ON issues FOR DELETE
TO anon, authenticated USING (true);

-- Add to realtime publication (idempotent)
DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE issues;
EXCEPTION
  WHEN duplicate_object THEN NULL;
  WHEN duplicate_table THEN NULL;
END $$;
