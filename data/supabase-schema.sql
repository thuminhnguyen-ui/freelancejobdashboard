create extension if not exists pgcrypto;

create table if not exists public.jobs (
    id text primary key,
    name text not null,
    assignees jsonb not null default '[]'::jsonb,
    price bigint null,
    timeline text not null,
    status text not null,
    notes text not null default '',
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = timezone('utc', now());
    return new;
end;
$$;

drop trigger if exists jobs_set_updated_at on public.jobs;

create trigger jobs_set_updated_at
before update on public.jobs
for each row
execute function public.set_updated_at();

alter table public.jobs enable row level security;

drop policy if exists "Allow anonymous read" on public.jobs;
create policy "Allow anonymous read"
on public.jobs
for select
to anon
using (true);

drop policy if exists "Allow anonymous insert" on public.jobs;
create policy "Allow anonymous insert"
on public.jobs
for insert
to anon
with check (true);

drop policy if exists "Allow anonymous update" on public.jobs;
create policy "Allow anonymous update"
on public.jobs
for update
to anon
using (true)
with check (true);

drop policy if exists "Allow anonymous delete" on public.jobs;
create policy "Allow anonymous delete"
on public.jobs
for delete
to anon
using (true);

do $$
begin
    if not exists (
        select 1
        from pg_publication_rel pr
        join pg_class c on c.oid = pr.prrelid
        join pg_namespace n on n.oid = c.relnamespace
        join pg_publication p on p.oid = pr.prpubid
        where p.pubname = 'supabase_realtime'
          and n.nspname = 'public'
          and c.relname = 'jobs'
    ) then
        alter publication supabase_realtime add table public.jobs;
    end if;
end;
$$;
