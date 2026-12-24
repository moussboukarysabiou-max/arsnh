-- ARSNH — progression pédagogique des apprenants
-- À exécuter une seule fois dans Supabase > SQL Editor.
create table if not exists public.arsnh_learning_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  visited jsonb not null default '[]'::jsonb,
  quizzes jsonb not null default '{}'::jsonb,
  learning_level text not null default 'Master'
    check (learning_level in ('Master','Doctorat')),
  active_domain text not null default 'A'
    check (active_domain in ('A','B','C','D','E','F')),
  updated_at timestamptz not null default now(),
  constraint arsnh_progress_visited_array check (jsonb_typeof(visited) = 'array'),
  constraint arsnh_progress_quizzes_object check (jsonb_typeof(quizzes) = 'object')
);
alter table public.arsnh_learning_progress enable row level security;
revoke all on table public.arsnh_learning_progress from anon;
grant select, insert, update on table public.arsnh_learning_progress to authenticated;
drop policy if exists "Learners read own ARSNH progress" on public.arsnh_learning_progress;
create policy "Learners read own ARSNH progress"
  on public.arsnh_learning_progress for select to authenticated
  using (auth.uid() = user_id);
drop policy if exists "Learners insert own ARSNH progress" on public.arsnh_learning_progress;
create policy "Learners insert own ARSNH progress"
  on public.arsnh_learning_progress for insert to authenticated
  with check (auth.uid() = user_id);
drop policy if exists "Learners update own ARSNH progress" on public.arsnh_learning_progress;
create policy "Learners update own ARSNH progress"
  on public.arsnh_learning_progress for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
create index if not exists arsnh_learning_progress_updated_at_idx
  on public.arsnh_learning_progress(updated_at desc);
