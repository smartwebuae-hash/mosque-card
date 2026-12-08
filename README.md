# موقع مسجد المرحوم غلوم علي عبد الله الخوري

موقع المسجد بثلاث لغات (العربية، English، اردو) ويعمل كتطبيق على الجوال (PWA):
- مواقيت الصلاة الحية مع عدّ تنازلي وأوقات الإقامة، ورابط المصدر الرسمي.
- عن المسجد، ومعرض الصور، ومصلى النساء، واتجاه القبلة، والقرآن الكريم، وخطبة الجمعة ودروس الأوقاف.
- الإبلاغ عن الأعطال مع صورة، ورقم مسؤول الصيانة (اتصال وواتساب).
- لوحة المسؤول لمتابعة البلاغات (رابط «دخول المسؤول» أسفل الصفحة).
- نموذج «تواصل معنا» يرسل إلى smartweb.uae@gmail.com عبر FormSubmit.

الصور مضمّنة داخل `index.html`. عند تغيير الملفات حدّث `CACHE_NAME` في `service-worker.js` ليصل التحديث للزوار.

## قاعدة البيانات (Supabase: مشروع rent-alnoud)
- `mosque_reports`: البلاغات. لا يمكن لأحد القراءة منها إلا المسؤول.
- `mosque_admins`: حسابات المسؤولين المسموح لهم.
- `submit_mosque_report(...)`: الدالة الوحيدة التي يستخدمها المصلّي للإرسال، وحدّها 30 بلاغاً كل 10 دقائق.
- المخطط كامل في `supabase/migrations/`.

### إضافة مسؤول
1. Supabase → Authentication → Users → Add user (بريد وكلمة مرور).
2. SQL Editor:
   ```sql
   insert into public.mosque_admins (user_id) select id from auth.users where email = 'EMAIL_HERE';
   ```

## النشر على Cloudflare Pages
Workers & Pages → Create → Pages → Connect to Git → اختر المستودع.
- Framework preset: None
- Build command: (فارغ)
- Build output directory: `/`

كل دفع إلى الفرع الرئيسي يحدّث الموقع تلقائياً.
