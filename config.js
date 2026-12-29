// من Supabase: Project Settings ← API (المفتاح العام anon فقط، ولا تضع service_role)
const SUPABASE_URL='https://YOUR-PROJECT.supabase.co', SUPABASE_ANON_KEY='YOUR-ANON-KEY';
const demo=SUPABASE_URL.includes('YOUR-PROJECT');
const db=(demo?mock:supabase).createClient(SUPABASE_URL,SUPABASE_ANON_KEY);
const TRACKS=['التقنية والذكاء الاصطناعي','الهندسة والطاقة والمياه','الصحة والدعم المجتمعي','التعليم','الإعلام الرقمي والتصميم','ريادة الأعمال والقانون والمجتمع'];
const $=s=>document.querySelector(s);
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>'&#'+c.charCodeAt(0)+';');
const url=v=>/^(https?:\/\/|m\d+\.jpg$)/i.test(v||'')?esc(v):'';
