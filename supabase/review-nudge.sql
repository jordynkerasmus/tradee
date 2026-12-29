-- Review-nudge automation (2026-12-29): subscription-check emails each
-- business 30 days after signup (then at most every 90 days) asking them to
-- share their profile link with recent clients. Run in Supabase -> SQL Editor.
alter table listings add column if not exists review_nudge_at timestamptz;
