-- Allow the new profile_share analytics event (2026-12-29).
-- Run in Supabase -> SQL Editor.
drop policy if exists "analytics_insert_public" on analytics_events;
create policy "analytics_insert_public"
  on analytics_events for insert to anon, authenticated
  with check (
    event_type in (
      'search_impression', 'profile_view', 'phone_click',
      'email_click', 'whatsapp_click', 'review_left', 'profile_share'
    )
  );
