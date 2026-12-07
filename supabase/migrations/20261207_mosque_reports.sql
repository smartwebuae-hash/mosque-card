-- بطاقة المسجد: جدول البلاغات (طُبّق على مشروع rent-alnoud)
create table public.mosque_reports (
  id bigint generated always as identity primary key,
  cat smallint not null check (cat between 0 and 6),
  place text not null check (char_length(place) between 1 and 60),
  descr text not null default '' check (char_length(descr) <= 300),
  phone text not null default '' check (char_length(phone) <= 20),
  photo text constraint mosque_reports_photo_check
    check (photo is null or (char_length(photo) <= 300000 and photo ~ '^data:image/jpeg;base64,[A-Za-z0-9+/]+=*$')),
  status smallint not null default 0 check (status between 0 and 2),
  created_at timestamptz not null default now()
);
create index mosque_reports_created_at_idx on public.mosque_reports (created_at desc);

-- قائمة المسؤولين: من فيها فقط يرى البلاغات
create table public.mosque_admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.mosque_reports enable row level security;
alter table public.mosque_admins enable row level security;

create function public.is_mosque_admin() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.mosque_admins where user_id = (select auth.uid())) $$;
revoke execute on function public.is_mosque_admin() from public, anon;
grant execute on function public.is_mosque_admin() to authenticated;

create policy "admins read reports" on public.mosque_reports for select to authenticated using ((select public.is_mosque_admin()));
create policy "admins update reports" on public.mosque_reports for update to authenticated using ((select public.is_mosque_admin())) with check ((select public.is_mosque_admin()));
create policy "admins delete reports" on public.mosque_reports for delete to authenticated using ((select public.is_mosque_admin()));
create policy "user sees own admin row" on public.mosque_admins for select to authenticated using (user_id = (select auth.uid()));

revoke all on public.mosque_reports from anon;
revoke insert on public.mosque_reports from authenticated;
revoke all on public.mosque_admins from anon;
revoke insert, update, delete on public.mosque_admins from authenticated;

-- المصلّي يرسل البلاغ عبر هذه الدالة فقط، وترجع رقم البلاغ (يُعرض كـ M-(1000+id))
create function public.submit_mosque_report(p_cat int, p_place text, p_desc text default '', p_phone text default '', p_photo text default null)
returns bigint
language plpgsql security definer set search_path = ''
as $$
declare v_id bigint;
begin
  if (select count(*) from public.mosque_reports where created_at > now() - interval '10 minutes') >= 30 then
    raise exception 'too_many_reports';
  end if;
  insert into public.mosque_reports (cat, place, descr, phone, photo)
  values (p_cat, btrim(p_place), btrim(coalesce(p_desc, '')), btrim(coalesce(p_phone, '')), nullif(p_photo, ''))
  returning id into v_id;
  return v_id;
end $$;
revoke execute on function public.submit_mosque_report(int, text, text, text, text) from public;
grant execute on function public.submit_mosque_report(int, text, text, text, text) to anon, authenticated;

alter publication supabase_realtime add table public.mosque_reports;

-- إضافة مسؤول (بعد إنشاء حسابه من Authentication → Users):
-- insert into public.mosque_admins (user_id) select id from auth.users where email = 'EMAIL_HERE';
