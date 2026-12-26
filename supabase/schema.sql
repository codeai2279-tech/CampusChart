create table if not exists public.study_tasks (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null,
  title text not null check (char_length(title) between 1 and 200),
  course text not null,
  due_label text not null,
  priority text not null check (priority in ('high', 'medium', 'low')),
  is_complete boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

alter table public.study_tasks enable row level security;

drop policy if exists "Students can read their own tasks"
  on public.study_tasks;
drop policy if exists "Students can create their own tasks"
  on public.study_tasks;
drop policy if exists "Students can update their own tasks"
  on public.study_tasks;

create policy "Students can read their own tasks"
  on public.study_tasks for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Students can create their own tasks"
  on public.study_tasks for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Students can update their own tasks"
  on public.study_tasks for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, insert, update on public.study_tasks to authenticated;
