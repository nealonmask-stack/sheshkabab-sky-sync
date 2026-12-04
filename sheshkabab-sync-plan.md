# شيش كباب — خطة مزامنة آمنة من Sky (مش أرشفة عمياء)

تاريخ التحضير: 2026-12-04 (الجمعة) ~17:40 بتوقيت القاهرة.
المشروع: https://sheshkabab.tech — الأدمن على Cloudflare Workers،
لوحة الأدمن admin.sheshkabab.tech، الـ API على Heroku،
الداتابيز Supabase. المستخدم بيضيف كورسات Sky هناك.
(المصدر: رسائل المستخدم 2026-12-04 14:19–14:24 UTC في الشات الجانبي.)

## القرار: Retool — ينفع لإيه ومينفعش لإيه

- ينفع: لوحة مراجعة وأرشفة يدوية سريعة. بيربط Supabase مباشرة
  (Postgres / Supabase resource)، وتقدر تعمل جدول كورسات تفلتر
  القديم والجديد وتأرشف بضغطة، من غير ما تبني أدمن من الصفر.
- الخطة المجانية: لحد 5 مستخدمين، تطبيقات غير محدودة،
  و500 تشغيل Workflow في الشهر — مزامنة يومية واحدة = ~30 تشغيل/شهر،
  فتكفي. الخطة المدفوعة Team بتبدأ من $10 لكل مستخدم بيبني/شهر.
  (مصدر: بحث 2026-12-04 — https://www.basedash.com/blog/best-bi-tools-for-supabase-2026
  و https://www.hackceleration.com/labs/compare/retool-vs-xano —
  الأسعار من مصادر ثانوية، اتأكد من retool.com/pricing قبل الدفع.)
- مينفعش: Retool مش أداة نقل ولا مزامنة لوحده. مفيش زرار
  "انقل من Sky" — لازم سكربت أو Workflow فيه منطق المقارنة
  بالـ sky_id، وRetool يبقى بس للمراجعة اليدوية بعدها.
- الخلاصة: افتح حساب مجاني لو عايز لوحة تظبيط، بس متستناش منه
  يحل المزامنة. والمشروع جاهز أصلاً، فمش محتاج تبني أدمن جديد.

## الأرشفة: متأرشفش كل حاجة قبل Snapshot حي

- أرشفة = `status = 'archived'` + `archived_at`، مش DELETE أبداً.
  القديم يفضل محفوظ وممكن يرجع.
- الخطر: لو أرشفت كل حاجة بناءً على ملف الـ 109 كورس القديم،
  ممكن كورسات السنة دي اللي على Sky دلوقتي (149 كورس اتعدّوا
  2026-12-04 الصبح) تختفي غلط لأنها مش في الملف القديم.
  فالخطوة الأولى: Snapshot حي من Sky النهاردة، وبعدين Diff،
  وبعدين أرشفة للي اختفى فعلاً بس.
- الموقع العام شيش كباب اتفتح 2026-12-04 15:38 UTC، بس الكراولر
  شاف العنوان ولينك دعم تليجرام بس (التطبيق JS) — عدد الكورسات
  المعروضة عليه مش متأكد منه من برّه، فمتعتمدش عليه.

## SQL جاهز — عدّل أسماء الجدول/الأعمدة الأول، وجرّب SELECT قبل أي UPDATE

```sql
-- 1) أعمدة التتبع (مرة واحدة، آمنة — IF NOT EXISTS)
ALTER TABLE courses
  ADD COLUMN IF NOT EXISTS sky_id int,
  ADD COLUMN IF NOT EXISTS source text DEFAULT 'sky',
  ADD COLUMN IF NOT EXISTS coverage text,
  ADD COLUMN IF NOT EXISTS status text DEFAULT 'active',
  ADD COLUMN IF NOT EXISTS last_seen_at timestamptz,
  ADD COLUMN IF NOT EXISTS archived_at timestamptz;

-- 2) Dry-run: شوف اللي هيتأرشف قبل ما تنفذ (بدّل courses و sky_id حسب جدولك)
-- الكورسات اللي مش موجودة في آخر Snapshot حي من Sky:
-- SELECT sky_id, name FROM courses
--  WHERE status = 'active' AND sky_id NOT IN (<ids من الـ snapshot الجديد>);

-- 3) التنفيذ بعد مراجعة الـ Dry-run:
-- UPDATE courses SET status = 'archived', archived_at = now()
--  WHERE status = 'active' AND sky_id NOT IN (<ids من الـ snapshot الجديد>);
-- INSERT الجديد + UPDATE السعر/التغطية ييجي من نتيجة الـ diff بتاع sky-sync.js،
-- مش يدوي — سكربت sky-sync.js موجود في:
-- workspace/goals/restore-two-stopped-course-platforms/files/sky-sync.js
```

## تجربة مثبتة على عينة (اتعملت النهاردة)

`node sky-sync.js diff --old snapshot-old.json --new snapshot-new.json`
النتيجة: أضاف 243 (سوبر فاينال، 350)، أرشف 24 (بيرجع 404 على Sky)،
وغيّر سعر 101 من 150 لـ 200. يعني المنطق شغال، واللي ناقص بس
تطبيقه على داتا شيش كباب الحقيقية.

## اللي يفكّ الموضوع (اختار الأسهل)

1. زيب مشروع شيش كباب كامل، أو
2. اسم جدول الكورسات في Supabase + هل فيه عمود لـ source id / status ولا لأ.
   (من غير باسوردات ولا توكنات في الشات — دي بتتحط في Supabase/الـ dashboard نفسه.)
