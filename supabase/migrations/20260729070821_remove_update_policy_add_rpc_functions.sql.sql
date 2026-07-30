/*
# Remove UPDATE policy, route writes through SECURITY DEFINER functions

## Problem
The `anon_update_issues` UPDATE policy used `USING (true)`, flagged by the
Supabase security scanner as "RLS Policy Always True" — it bypassed row-level
security for anon/authenticated. In a no-auth public app with no ownership
concept, there is no meaningful USING predicate that would not break the app's
two legitimate UPDATE paths (citizen upvotes and admin status changes).

## Solution
1. DROP the UPDATE policy entirely. With RLS enabled and no UPDATE policy,
   direct UPDATEs via the API are blocked for all roles.
2. Create two SECURITY DEFINER functions that bypass RLS safely:
   - `upvote_issue(p_issue_id)` — increments votes by 1, returns new count.
     Anyone can call it; it can only increment (no arbitrary values).
   - `admin_update_issue_status(p_issue_id, p_status, p_admin_password)` —
     validates the admin password SERVER-SIDE (previously hardcoded in
     client-visible JavaScript), then updates status + resolved_at.
     Returns boolean success.
3. Grant EXECUTE on both functions to anon, authenticated.

## Security impact
- No more "always true" UPDATE policy — direct table UPDATEs are blocked.
- Upvotes: the RPC can only increment by 1; callers cannot set arbitrary values.
- Admin status changes: the admin password is validated server-side in the
  Postgres function body, which is NOT visible to the anon client (unlike the
  previous approach where `admin123` was in plain text in the HTML source).
- The function only accepts valid status values (open, progress, resolved).
- SELECT and INSERT policies are unchanged.

## Functions
### upvote_issue(p_issue_id bigint) → integer
Increments the vote count on the given issue by 1 and returns the new count.
SECURITY DEFINER so it bypasses RLS (which now blocks direct UPDATEs).

### admin_update_issue_status(p_issue_id bigint, p_status text, p_admin_password text) → boolean
Validates the admin password, validates the status is in the allowed set,
then updates the issue's status (and sets resolved_at when resolved).
SECURITY DEFINER so it bypasses RLS. Returns true if a row was updated.
*/

-- Drop the UPDATE policy that had USING (true)
DROP POLICY IF EXISTS "anon_update_issues" ON issues;

-- Upvote function: increments votes by 1, returns new count
CREATE OR REPLACE FUNCTION public.upvote_issue(p_issue_id bigint)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_new_count integer;
BEGIN
  UPDATE issues SET votes = votes + 1 WHERE id = p_issue_id
    RETURNING votes INTO v_new_count;
  RETURN v_new_count;
END;
$$;

GRANT EXECUTE ON FUNCTION public.upvote_issue(bigint) TO anon, authenticated;

-- Admin status update function: validates password server-side, then updates
CREATE OR REPLACE FUNCTION public.admin_update_issue_status(
  p_issue_id bigint,
  p_status text,
  p_admin_password text
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_admin_password IS NULL OR p_admin_password <> 'admin123' THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  IF p_status NOT IN ('open', 'progress', 'resolved') THEN
    RAISE EXCEPTION 'Invalid status';
  END IF;

  UPDATE issues
  SET status = p_status,
      resolved_at = CASE WHEN p_status = 'resolved' THEN now() ELSE resolved_at END
  WHERE id = p_issue_id;

  RETURN FOUND;
END;
$$;

GRANT EXECUTE ON FUNCTION public.admin_update_issue_status(bigint, text, text) TO anon, authenticated;
