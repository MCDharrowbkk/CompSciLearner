-- Harrow CS Learning Hub starter schema
-- Run this in Supabase SQL Editor after creating your project.

create extension if not exists "pgcrypto";

create type public.member_role as enum ('teacher', 'student');
create type public.assignment_type as enum ('reading', 'quiz', 'code_task', 'reflection');
create type public.assignment_status as enum ('draft', 'scheduled', 'published', 'closed');
create type public.submission_status as enum ('not_started', 'in_progress', 'submitted', 'returned');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text not null,
  avatar_url text,
  school_domain text generated always as (split_part(email, '@', 2)) stored,
  created_at timestamptz not null default now()
);

create table public.courses (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  code text not null unique,
  year_group text,
  subject text not null default 'Computer Science',
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now()
);

create table public.class_members (
  course_id uuid not null references public.courses(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  role public.member_role not null,
  joined_at timestamptz not null default now(),
  primary key (course_id, profile_id)
);

create table public.assignments (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  assignment_type public.assignment_type not null,
  instructions text not null default '',
  due_at timestamptz,
  status public.assignment_status not null default 'draft',
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.assignment_recipients (
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  assigned_at timestamptz not null default now(),
  primary key (assignment_id, profile_id)
);

create table public.submissions (
  id uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  status public.submission_status not null default 'not_started',
  response_text text,
  score numeric(5,2),
  submitted_at timestamptz,
  returned_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (assignment_id, student_id)
);

create table public.progress_events (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  assignment_id uuid references public.assignments(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  event_type text not null,
  event_label text not null,
  value numeric(8,2),
  created_at timestamptz not null default now()
);

create table public.teacher_feedback (
  id uuid primary key default gen_random_uuid(),
  submission_id uuid not null references public.submissions(id) on delete cascade,
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  comment text not null,
  created_at timestamptz not null default now()
);

create or replace function public.is_course_teacher(target_course_id uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.class_members
    where course_id = target_course_id
      and profile_id = auth.uid()
      and role = 'teacher'
  );
$$;

create or replace function public.is_course_member(target_course_id uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.class_members
    where course_id = target_course_id
      and profile_id = auth.uid()
  );
$$;

alter table public.profiles enable row level security;
alter table public.courses enable row level security;
alter table public.class_members enable row level security;
alter table public.assignments enable row level security;
alter table public.assignment_recipients enable row level security;
alter table public.submissions enable row level security;
alter table public.progress_events enable row level security;
alter table public.teacher_feedback enable row level security;

create policy "Profiles are visible to course peers"
on public.profiles for select
using (
  id = auth.uid()
  or exists (
    select 1
    from public.class_members mine
    join public.class_members peer on peer.course_id = mine.course_id
    where mine.profile_id = auth.uid()
      and peer.profile_id = profiles.id
  )
);

create policy "Users can update own profile"
on public.profiles for update
using (id = auth.uid())
with check (id = auth.uid());

create policy "Course members can read courses"
on public.courses for select
using (public.is_course_member(id));

create policy "Teachers can create courses"
on public.courses for insert
with check (created_by = auth.uid());

create policy "Course teachers can update courses"
on public.courses for update
using (public.is_course_teacher(id))
with check (public.is_course_teacher(id));

create policy "Course members can read memberships"
on public.class_members for select
using (public.is_course_member(course_id));

create policy "Course teachers can manage memberships"
on public.class_members for all
using (public.is_course_teacher(course_id))
with check (public.is_course_teacher(course_id));

create policy "Course members can read assignments"
on public.assignments for select
using (public.is_course_member(course_id));

create policy "Course teachers can manage assignments"
on public.assignments for all
using (public.is_course_teacher(course_id))
with check (public.is_course_teacher(course_id));

create policy "Teachers and assigned students can read recipients"
on public.assignment_recipients for select
using (
  profile_id = auth.uid()
  or exists (
    select 1
    from public.assignments a
    where a.id = assignment_recipients.assignment_id
      and public.is_course_teacher(a.course_id)
  )
);

create policy "Course teachers can manage recipients"
on public.assignment_recipients for all
using (
  exists (
    select 1
    from public.assignments a
    where a.id = assignment_recipients.assignment_id
      and public.is_course_teacher(a.course_id)
  )
)
with check (
  exists (
    select 1
    from public.assignments a
    where a.id = assignment_recipients.assignment_id
      and public.is_course_teacher(a.course_id)
  )
);

create policy "Students can read own submissions and teachers can read class submissions"
on public.submissions for select
using (
  student_id = auth.uid()
  or exists (
    select 1
    from public.assignments a
    where a.id = submissions.assignment_id
      and public.is_course_teacher(a.course_id)
  )
);

create policy "Students can create own submissions"
on public.submissions for insert
with check (student_id = auth.uid());

create policy "Students update own active submissions"
on public.submissions for update
using (student_id = auth.uid())
with check (student_id = auth.uid());

create policy "Teachers can update submissions for their courses"
on public.submissions for update
using (
  exists (
    select 1
    from public.assignments a
    where a.id = submissions.assignment_id
      and public.is_course_teacher(a.course_id)
  )
)
with check (
  exists (
    select 1
    from public.assignments a
    where a.id = submissions.assignment_id
      and public.is_course_teacher(a.course_id)
  )
);

create policy "Students and teachers can read progress"
on public.progress_events for select
using (student_id = auth.uid() or public.is_course_teacher(course_id));

create policy "Students can add own progress events"
on public.progress_events for insert
with check (student_id = auth.uid() and public.is_course_member(course_id));

create policy "Feedback visible to submission owner and class teachers"
on public.teacher_feedback for select
using (
  exists (
    select 1
    from public.submissions s
    join public.assignments a on a.id = s.assignment_id
    where s.id = teacher_feedback.submission_id
      and (s.student_id = auth.uid() or public.is_course_teacher(a.course_id))
  )
);

create policy "Teachers can add feedback"
on public.teacher_feedback for insert
with check (
  teacher_id = auth.uid()
  and exists (
    select 1
    from public.submissions s
    join public.assignments a on a.id = s.assignment_id
    where s.id = teacher_feedback.submission_id
      and public.is_course_teacher(a.course_id)
  )
);
