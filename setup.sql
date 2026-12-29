create table admins(user_id uuid primary key references auth.users on delete cascade);
create table mentors(id bigint generated always as identity primary key, name text not null, track text, offer text, phone text, photo_url text, sort int default 0);
create table participants(id bigint generated always as identity primary key, code uuid not null unique default gen_random_uuid(), full_name text not null check(length(full_name)<=80), major text check(length(major)<=80), phone text not null unique, track text, is_minor bool not null default false, guardian_ok bool not null default false, created_at timestamptz default now());
create table submissions(participant_id bigint primary key references participants on delete cascade, title text check(length(title)<=200), problem text check(length(problem)<=3000), solution text check(length(solution)<=4000), link text check(length(link)<=500), tools text check(length(tools)<=300), publish_ok bool default false, approved bool default false, winner bool default false, updated_at timestamptz default now());
create table settings(id int primary key check(id=1), start_at timestamptz, end_at timestamptz, prizes text);
insert into settings values(1,'2026-12-31 06:00+02','2027-01-01 06:00+02','تُعلن بعد تأكيدها.');

create function is_admin() returns bool language sql security definer set search_path=public as $$ select exists(select 1 from admins where user_id=auth.uid()) $$;
alter table admins enable row level security;
alter table mentors enable row level security;
alter table participants enable row level security;
alter table submissions enable row level security;
alter table settings enable row level security;
create policy a on mentors for all using(is_admin()) with check(is_admin());
create policy a on participants for all using(is_admin()) with check(is_admin());
create policy a on submissions for all using(is_admin()) with check(is_admin());
create policy a on settings for all using(is_admin()) with check(is_admin());
create policy r on settings for select using(true);

create function register(p_name text,p_major text,p_phone text,p_track text,p_minor bool,p_guardian bool) returns uuid language plpgsql security definer set search_path=public as $$
declare c uuid; begin
 if p_minor and not p_guardian then raise exception 'guardian'; end if;
 if p_phone !~ '^[+0-9]{9,15}$' or trim(p_name)='' then raise exception 'invalid'; end if;
 insert into participants(full_name,major,phone,track,is_minor,guardian_ok) values(trim(p_name),p_major,p_phone,p_track,p_minor,p_guardian) returning code into c;
 return c; end $$;
create function me(p_code uuid) returns table(num bigint,full_name text,major text,track text) language sql security definer set search_path=public as $$ select id,full_name,major,track from participants where code=p_code $$;
create function mentors_public() returns table(id bigint,name text,track text,offer text,photo_url text) language sql security definer set search_path=public as $$ select id,name,track,offer,photo_url from mentors order by sort,id $$;
create function mentor_contacts(p_code uuid) returns table(id bigint,phone text) language sql security definer set search_path=public as $$ select m.id,m.phone from mentors m where exists(select 1 from participants p where p.code=p_code) $$;
create function submit_work(p_code uuid,p_title text,p_problem text,p_solution text,p_link text,p_tools text,p_publish bool) returns void language plpgsql security definer set search_path=public as $$
declare pid bigint; begin
 select id into pid from participants where code=p_code;
 if pid is null then raise exception 'code'; end if;
 if not exists(select 1 from settings where now() between start_at and end_at) then raise exception 'closed'; end if;
 insert into submissions(participant_id,title,problem,solution,link,tools,publish_ok) values(pid,p_title,p_problem,p_solution,p_link,p_tools,p_publish)
 on conflict(participant_id) do update set title=excluded.title,problem=excluded.problem,solution=excluded.solution,link=excluded.link,tools=excluded.tools,publish_ok=excluded.publish_ok,approved=false,winner=false,updated_at=now(); end $$;
create function gallery() returns table(title text,solution text,link text,full_name text,track text,winner bool) language sql security definer set search_path=public as $$ select s.title,s.solution,s.link,p.full_name,p.track,s.winner from submissions s join participants p on p.id=s.participant_id where s.approved and s.publish_ok order by s.winner desc,s.updated_at $$;

insert into storage.buckets(id,name,public) values('media','media',true) on conflict do nothing;
create policy media_admin on storage.objects for all using(bucket_id='media' and is_admin()) with check(bucket_id='media' and is_admin());

insert into mentors(name,track,sort)
select n,t,o from (values
('عمر حمدية',1,1),('أحمد الحايك',1,2),('عيد أبو بيض',1,3),('سعد عاشور',2,4),('محمد السعدي',2,5),('نداء المدهون',3,6),('مريم طبيل',3,7),('محمد أبو شمالة',4,8),('سمر حجازي',4,9),('نور الدين الكيلاني',5,10),('دانيا عابد',5,11),('محمود الزعانين',6,12),('رغد مصطفى',6,13)) v(n,i,o)
cross join lateral (select (array['التقنية والذكاء الاصطناعي','الهندسة والطاقة والمياه','الصحة والدعم المجتمعي','التعليم','الإعلام الرقمي والتصميم','ريادة الأعمال والقانون والمجتمع'])[i] t) x;

create table questions(id bigint generated always as identity primary key, question text not null check(length(question)<=500), answer text, participant_id bigint references participants on delete cascade);
alter table questions enable row level security;
create policy a on questions for all using(is_admin()) with check(is_admin());
create function faq() returns table(question text,answer text) language sql security definer set search_path=public as $$ select question,answer from questions where coalesce(answer,'')<>'' order by id $$;
create function ask_question(p_code uuid,p_q text) returns void language plpgsql security definer set search_path=public as $$
declare pid bigint; begin
 select id into pid from participants where code=p_code;
 if pid is null or (select count(*) from questions where participant_id=pid)>=10 then raise exception 'denied'; end if;
 insert into questions(question,participant_id) values(p_q,pid); end $$;
insert into questions(question,answer) values ('هل المشاركة مجانية؟','نعم، مجانية ومفتوحة لكل التخصصات.'),('هل أشارك ضمن فريق؟','لا، التحدي فردي، ويمكنك استشارة مرشد مسارك.'),('هل يجب أن أعمل 24 ساعة متواصلة؟','لا، هي مهلة التسليم فقط. خذ قسطك من الراحة.'),('هل أستطيع استخدام الذكاء الاصطناعي؟','نعم، مع ذكر الأدوات وفهم ما تقدمه.'),('ماذا لو انقطع الإنترنت؟','مسودتك تُحفظ على جهازك والصفحة مفتوحة أو بعد إغلاقها. أرسلها عند عودة الاتصال قبل انتهاء الوقت.'),('هل أستطيع تعديل عملي بعد إرساله؟','نعم، حتى انتهاء وقت التسليم.');

update mentors set photo_url='m'||sort||'.jpg', offer='توجيه وإرشاد المشاركين في هذا المسار';
alter table settings add column if not exists headline text, add column if not exists quotes text;
