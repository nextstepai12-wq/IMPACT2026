const mock={createClient:()=>{
const T='التقنية والذكاء الاصطناعي,الهندسة والطاقة والمياه,الصحة والدعم المجتمعي,التعليم,الإعلام الرقمي والتصميم,ريادة الأعمال والقانون والمجتمع'.split(',');
const seed={mentors:'عمر حمدية,أحمد الحايك,عيد أبو بيض,سعد عاشور,محمد السعدي,نداء المدهون,مريم طبيل,محمد أبو شمالة,سمر حجازي,نور الدين الكيلاني,دانيا عابد,محمود الزعانين,رغد مصطفى'.split(',').map((n,i)=>({id:i+1,name:n,track:T[[0,0,0,1,1,2,2,3,3,4,4,5,5][i]],offer:'توجيه وإرشاد المشاركين في هذا المسار',phone:'',photo_url:'m'+(i+1)+'.jpg',sort:i+1})),
participants:[],
submissions:[],
settings:[{id:1,start_at:'2026-12-31T06:00+02:00',end_at:'2027-01-01T06:00+02:00',prizes:'تُعلن بعد تأكيدها.'}],
questions:[['هل المشاركة مجانية؟','نعم، مجانية ومفتوحة لكل التخصصات.'],['هل أشارك ضمن فريق؟','لا، التحدي فردي، ويمكنك استشارة مرشد مسارك.'],['ماذا لو انقطع الإنترنت؟','مسودتك تُحفظ على جهازك، فأرسلها عند عودة الاتصال قبل انتهاء الوقت.']].map((q,i)=>({id:i+1,question:q[0],answer:q[1]}))};
let db;try{db=JSON.parse(localStorage.getItem('demo4'))}catch{}db=db||seed;
const save=()=>{try{localStorage.setItem('demo4',JSON.stringify(db))}catch{}},ok=data=>Promise.resolve({data,error:null});
const P=c=>db.participants.find(p=>p.code===c);
const rpc={is_admin:()=>true,
register:a=>{if(a.p_minor&&!a.p_guardian)throw{message:'guardian'};const id=Date.now(),code='demo-'+id;db.participants.push({id,code,full_name:a.p_name,major:a.p_major,phone:a.p_phone,track:a.p_track,is_minor:a.p_minor,guardian_ok:a.p_guardian});return code},
me:a=>P(a.p_code)?[{num:db.participants.indexOf(P(a.p_code))+1,...P(a.p_code)}]:[],
mentors_public:()=>db.mentors,mentor_contacts:a=>P(a.p_code)?db.mentors:[],
submit_work:a=>{const id=P(a.p_code).id;db.submissions=db.submissions.filter(s=>s.participant_id!=id);db.submissions.push({participant_id:id,title:a.p_title,problem:a.p_problem,solution:a.p_solution,link:a.p_link,tools:a.p_tools,publish_ok:a.p_publish,approved:false,winner:false})},
gallery:()=>db.submissions.filter(s=>s.approved&&s.publish_ok).map(s=>({...db.participants.find(p=>p.id==s.participant_id),...s})),
faq:()=>db.questions.filter(q=>q.answer),ask_question:a=>{db.questions.push({id:Date.now(),question:a.p_q,answer:null})}};
function from(t){let op='sel',val,key,v,join,one;const q={select(c){join=c&&c.includes('participants(');return q},single(){one=1;return q},order(){return q},eq(k,x){key=k;v=x;return q},update(o){op='up';val=o;return q},insert(o){op='in';val=o;return q},delete(){op='del';return q},
then(res,rej){const hit=r=>r[key]==v;if(op=='up')db[t].filter(hit).forEach(r=>Object.assign(r,val));if(op=='in')db[t].push({id:Date.now(),...val});if(op=='del'){db[t]=db[t].filter(r=>!hit(r));if(t=='participants')db.submissions=db.submissions.filter(s=>s.participant_id!=v)}if(op!='sel')save();
let d=db[t];if(join)d=d.map(s=>({...s,participants:(({full_name,major,phone,track})=>({full_name,major,phone,track}))(db.participants.find(p=>p.id==s.participant_id))}));return ok(one?d[0]:d).then(res,rej)}};return q}
return{from,rpc:(n,a)=>{try{const d=rpc[n](a);save();return ok(d)}catch(error){return Promise.resolve({data:null,error})}},
auth:{getSession:()=>ok({session:{}}),signInWithPassword:()=>ok({}),signOut:()=>ok()},
storage:{from:()=>({upload:()=>Promise.resolve({error:{message:'رفع الصور يعمل في النسخة الفعلية'}})})}}}};
