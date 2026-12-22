-- 在 Supabase 项目的 SQL Editor 中执行
create table if not exists public.survey_responses (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  identity text not null,
  organization text,
  major text,
  experience text,
  awareness text not null,
  participation text not null,
  cooperation text[] not null default '{}',
  effect text not null,
  problems text[] not null default '{}',
  needs text[] not null default '{}',
  suggestion text
);

-- 管理员名单：只允许被明确加入此表的已登录用户读取问卷
create table if not exists public.survey_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.survey_responses enable row level security;
alter table public.survey_admins enable row level security;

-- 任何访客可提交，但不能读取或修改已提交的数据
drop policy if exists "public can submit survey" on public.survey_responses;
create policy "public can submit survey"
on public.survey_responses for insert
to anon, authenticated
with check (
  identity in ('学生','教师','企业管理人员','企业员工/技术人员','其他')
  and length(coalesce(organization,'')) <= 120
  and length(coalesce(major,'')) <= 120
  and length(coalesce(experience,'')) <= 60
  and length(coalesce(suggestion,'')) <= 2000
);

-- 只有 survey_admins 中的用户可以查看问卷
drop policy if exists "admins can read survey" on public.survey_responses;
create policy "admins can read survey"
on public.survey_responses for select
to authenticated
using (exists (
  select 1 from public.survey_admins a where a.user_id = auth.uid()
));

-- 管理员表本身不对普通用户开放读取/写入
-- 管理员账号创建后，由项目所有者在 SQL Editor 中执行：
-- insert into public.survey_admins(user_id)
-- select id from auth.users where email = '管理员登录邮箱';
