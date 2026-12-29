// المفتاح العام (publishable) فقط، ولا تضع secret أو service_role
const SUPABASE_URL='https://fwlwkshvrxhctplfbdfq.supabase.co', SUPABASE_ANON_KEY='sb_publishable__YvkD5iBjpu6BCFnrjkeAQ_kWc0QPYk';
const demo=SUPABASE_URL.includes('YOUR-PROJECT');
const db=(demo?mock:supabase).createClient(SUPABASE_URL,SUPABASE_ANON_KEY,{db:{schema:'impact'}});
const TRACKS=['التقنية والذكاء الاصطناعي','الهندسة والطاقة والمياه','الصحة والدعم المجتمعي','التعليم','الإعلام الرقمي والتصميم','ريادة الأعمال والقانون والمجتمع'];
const $=s=>document.querySelector(s);
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>'&#'+c.charCodeAt(0)+';');
const url=v=>/^(https?:\/\/|m\d+\.jpg$)/i.test(v||'')?esc(v):'';
