# بطاقة المسجد الذكية

صفحة واحدة (`index.html`) تفتح من ملصق QR أو NFC على باب المسجد: مواقيت الصلاة لمدينة العين، وخطبة الجمعة بخمس لغات، والإبلاغ عن الأعطال، ولوحة المسؤول.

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
