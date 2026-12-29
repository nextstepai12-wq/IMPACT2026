# 24 ساعة لصناعة الأثر
1. أنشئ مشروعًا في Supabase، ثم نفّذ `setup.sql` في SQL Editor.
2. من Authentication أنشئ مستخدم المدير، وأوقف خيار تسجيل المستخدمين الجدد، ثم نفّذ:
   `insert into admins select id from auth.users where email='بريدك';`
3. ضع رابط المشروع ومفتاح anon في `config.js`.
4. ارفع كل الملفات إلى مستودع GitHub، ثم Settings ← Pages ← Deploy from branch (main).
5. افتح `admin.html` وأضف صور المرشدين وأرقامهم وما يقدمه كل منهم.
6. جرّب التسجيل ثم احذف بيانات التجربة. للتجربة قبل 31/12 قدّم وقت البداية مؤقتًا من الإعدادات.
