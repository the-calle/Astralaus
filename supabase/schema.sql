-- Run this once in the Supabase SQL editor for the Astralaus project.
create table if not exists public.wishes (
  id uuid primary key default gen_random_uuid(),
  message text not null check (char_length(btrim(message)) between 1 and 140),
  created_at timestamptz not null default now()
);

create table if not exists public.astralaus_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.wishes enable row level security;
alter table public.astralaus_admins enable row level security;

grant select, insert on public.wishes to anon, authenticated;
grant delete on public.wishes to authenticated;
revoke all on public.astralaus_admins from anon, authenticated;
grant select on public.astralaus_admins to authenticated;

drop policy if exists "Anyone can read wishes" on public.wishes;
create policy "Anyone can read wishes"
  on public.wishes for select to anon, authenticated using (true);

drop policy if exists "Anyone can publish a wish" on public.wishes;
create policy "Anyone can publish a wish"
  on public.wishes for insert to anon, authenticated
  with check (char_length(btrim(message)) between 1 and 140);

drop policy if exists "Admins can read their admin record" on public.astralaus_admins;
create policy "Admins can read their admin record"
  on public.astralaus_admins for select to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.astralaus_is_admin()
returns boolean
language sql
security definer
set search_path = ''
stable
as $$
  select exists (
    select 1 from public.astralaus_admins
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.astralaus_is_admin() from public;
grant execute on function public.astralaus_is_admin() to authenticated;

drop policy if exists "Admins can delete wishes" on public.wishes;
create policy "Admins can delete wishes"
  on public.wishes for delete to authenticated
  using (public.astralaus_is_admin());

-- Enable realtime updates so new and removed messages appear without a refresh.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'wishes'
  ) then
    alter publication supabase_realtime add table public.wishes;
  end if;
end;
$$;

-- After creating your admin account under Authentication > Users, replace the
-- UUID below with its user ID and run this statement to grant admin access:
-- insert into public.astralaus_admins (user_id) values ('YOUR-AUTH-USER-UUID');
