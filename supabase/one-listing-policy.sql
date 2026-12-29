-- One listing per business (2026-12-29): reject a NEW listing whose phone
-- number already exists on another listing. Compares digits only, ignoring
-- leading 0 / +27, so +27821234567 and 0821234567 are the same number.
-- Run in Supabase -> SQL Editor.

create or replace function public.reject_duplicate_phone()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  norm text;
begin
  norm := regexp_replace(coalesce(new.phone, ''), '\D', '', 'g');
  norm := regexp_replace(norm, '^(27|0)', '');
  if norm = '' then
    return new;
  end if;
  if exists (
    select 1 from listings l
    where l.id is distinct from new.id
      and regexp_replace(regexp_replace(coalesce(l.phone, ''), '\D', '', 'g'), '^(27|0)', '') = norm
  ) then
    raise exception 'A listing with this phone number already exists. Each business gets one listing.';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_reject_duplicate_phone on listings;
create trigger trg_reject_duplicate_phone
  before insert on listings
  for each row execute function public.reject_duplicate_phone();

-- Verify: should list the trigger
select tgname from pg_trigger where tgrelid = 'listings'::regclass and tgname = 'trg_reject_duplicate_phone';
