-- ClassMaster / tuition-class-manager schema
-- Run this in the Supabase SQL editor after creating a project.
-- Then promote your first account to admin (see the bottom of this file).

create extension if not exists "pgcrypto";

-- Profiles mirror auth.users and store app roles.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  full_name text,
  role text not null default 'user',
  created_at timestamptz not null default now()
);

-- Extra student fields, keyed by the same id as profiles / auth.users.
create table if not exists public.student_details (
  id uuid primary key references public.profiles (id) on delete cascade,
  school text,
  grade text,
  student_reg_no text,
  date_of_birth date,
  address text,
  parent_name text,
  parent_phone text
);

create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  code text,
  created_at timestamptz not null default now()
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid references public.subjects (id),
  tutor_id uuid references public.profiles (id),
  grade text,
  day text,
  start_time time,
  end_time time,
  monthly_fee numeric not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Keep the foreign-key name the app uses in its select:
-- profiles!classes_tutor_id_fkey(*)
do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'classes_tutor_id_fkey'
  ) then
    alter table public.classes
      add constraint classes_tutor_id_fkey
      foreign key (tutor_id) references public.profiles (id);
  end if;
end $$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    coalesce(new.raw_user_meta_data ->> 'role', 'user')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

create or replace function public.delete_user_completely(target_user_id uuid)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  requester_role text;
begin
  select role into requester_role from public.profiles where id = auth.uid();

  if requester_role not in ('admin', 'staff') then
    raise exception 'Access Denied: User role % is not authorized.', requester_role;
  end if;

  delete from auth.users where id = target_user_id;
end;
$$;

grant execute on function public.delete_user_completely(uuid) to authenticated;

create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid();
$$;

grant execute on function public.current_user_role() to authenticated;

alter table public.profiles enable row level security;
alter table public.student_details enable row level security;
alter table public.subjects enable row level security;
alter table public.classes enable row level security;

drop policy if exists "Authenticated users can read profiles" on public.profiles;
create policy "Authenticated users can read profiles"
  on public.profiles for select
  to authenticated
  using (true);

drop policy if exists "Users can update their own profile" on public.profiles;
create policy "Users can update their own profile"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "Admins and staff can update profiles" on public.profiles;
create policy "Admins and staff can update profiles"
  on public.profiles for update
  to authenticated
  using (public.current_user_role() in ('admin', 'staff'))
  with check (public.current_user_role() in ('admin', 'staff'));

drop policy if exists "Authenticated users can read student details" on public.student_details;
create policy "Authenticated users can read student details"
  on public.student_details for select
  to authenticated
  using (true);

drop policy if exists "Admins and staff can write student details" on public.student_details;
create policy "Admins and staff can write student details"
  on public.student_details for all
  to authenticated
  using (public.current_user_role() in ('admin', 'staff'))
  with check (public.current_user_role() in ('admin', 'staff'));

drop policy if exists "Authenticated users can read subjects" on public.subjects;
create policy "Authenticated users can read subjects"
  on public.subjects for select
  to authenticated
  using (true);

drop policy if exists "Admins and staff can write subjects" on public.subjects;
create policy "Admins and staff can write subjects"
  on public.subjects for all
  to authenticated
  using (public.current_user_role() in ('admin', 'staff'))
  with check (public.current_user_role() in ('admin', 'staff'));

drop policy if exists "Authenticated users can read classes" on public.classes;
create policy "Authenticated users can read classes"
  on public.classes for select
  to authenticated
  using (true);

drop policy if exists "Admins and staff can write classes" on public.classes;
create policy "Admins and staff can write classes"
  on public.classes for all
  to authenticated
  using (public.current_user_role() in ('admin', 'staff'))
  with check (public.current_user_role() in ('admin', 'staff'));

grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.student_details to authenticated;
grant select, insert, update, delete on public.subjects to authenticated;
grant select, insert, update, delete on public.classes to authenticated;

-- After you register the first account in the app, promote it:
-- update public.profiles set role = 'admin' where email = 'you@example.com';
