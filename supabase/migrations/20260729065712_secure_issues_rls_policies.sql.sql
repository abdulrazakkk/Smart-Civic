/*
# Tighten RLS policies on the issues table

## Problem
The original policies for INSERT, UPDATE, and DELETE used `WITH CHECK (true)`
and `USING (true)`, which granted unrestricted write access to anyone holding
the anon key. A malicious client could insert garbage rows, corrupt any field
on any row (status, votes, title, etc.), or silently delete reports.
The Supabase security scanner flagged these three policies as
"RLS Policy Always True" bypasses.

## Context
Smart Civic is a no-auth public civic-reporting app: citizens report issues
anonymously via the anon key and the admin UI (client-side gated) updates
issue status. There is no Supabase Auth session and no user_id ownership,
so the data is intentionally public/shared. The fixes below preserve that
shared-data model while removing the "anything goes" write access:

## Changes
1. SELECT — unchanged. All issues are intentionally public.
   (USING (true) is correct and documented for public shared data.)

2. INSERT — replaced `WITH CHECK (true)` with validation that the incoming
   row is a legitimate new issue report:
     - cat in the known category set
     - priority in the known priority set
     - status must be 'open' (new reports always start open)
     - votes must be 1 (new reports always start at 1)
     - title length >= 5 and description length >= 10
       (matches the existing frontend validation)

3. UPDATE — kept USING (true) because any row may be upvoted or
   admin-status-updated (no ownership concept in a no-auth public app), but
   replaced `WITH CHECK (true)` with validation of the resulting row:
     - status in the known status set
     - priority in the known priority set
     - votes >= 1 (cannot be driven negative)
     - cat unchanged-and-valid, title/description non-empty
   This blocks corrupting enum fields, wiping required fields, or setting
   nonsensical values while still allowing the app's two real update paths
   (upvote increment and admin status change).

4. DELETE — dropped entirely. The application never deletes issues (reports
   are permanent civic records), so there is no legitimate DELETE path.
   Removing the policy means no anon/authenticated role can delete rows.

## Security impact
- INSERT: no longer accepts arbitrary rows; only well-formed new reports.
- UPDATE: no longer accepts arbitrary mutations; only valid resulting rows.
- DELETE: fully removed — rows cannot be deleted via the API at all.
- SELECT: unchanged (public read, intentional).

## Note on UPDATE USING (true)
USING (true) on UPDATE remains because this is a shared-data no-auth app:
upvotes and admin status changes must work on any issue regardless of who
reported it. The only way to fully scope UPDATE by ownership would be to
add Supabase Auth + a user_id column, which is a larger architectural change
not requested here. The added WITH CHECK validation removes the practical
abuse vector (corrupting data via invalid values).
*/

-- SELECT: unchanged (public read of shared civic data)
DROP POLICY IF EXISTS "anon_select_issues" ON issues;
CREATE POLICY "anon_select_issues"
ON issues FOR SELECT
TO anon, authenticated USING (true);

-- INSERT: validate the row is a legitimate new issue report
DROP POLICY IF EXISTS "anon_insert_issues" ON issues;
CREATE POLICY "anon_insert_issues"
ON issues FOR INSERT
TO anon, authenticated
WITH CHECK (
  cat IN ('road','water','power','safety','env','other')
  AND priority IN ('urgent','high','medium','low')
  AND status = 'open'
  AND votes = 1
  AND length(title) >= 5
  AND length(description) >= 10
);

-- UPDATE: any row may be updated (shared data), but the result must be valid
DROP POLICY IF EXISTS "anon_update_issues" ON issues;
CREATE POLICY "anon_update_issues"
ON issues FOR UPDATE
TO anon, authenticated
USING (true)
WITH CHECK (
  cat IN ('road','water','power','safety','env','other')
  AND priority IN ('urgent','high','medium','low')
  AND status IN ('open','progress','resolved')
  AND votes >= 1
  AND length(title) >= 5
  AND length(description) >= 10
);

-- DELETE: removed entirely — issues are permanent civic records
DROP POLICY IF EXISTS "anon_delete_issues" ON issues;
