// ============================================================================
// sky-direct-sync.js — مزامنة مباشرة Sky JesoorLMS -> SheshKabab (Supabase)
// مباشرة: Sky -> SQL جاهز لجدول courses في Supabase، من غير EC2 ولا سيرفر
// في النص ولا أي مكتبات خارجية. Node 20+ فقط (fetch مدمج).
//
// الفكرة:
//   1) يجيب كورسات Sky الحية من /lessons (Inertia JSON، من غير تسجيل دخول).
//   2) المفتاح هو الـ ID الرقمي بتاع Sky، مش الاسم. الـ slug في شيش كباب
//      بيكون sky-{id} (مثال: sky-230) — ده اللي بيمنع التكرار واللخبطة.
//   3) بينضف الأسماء العربية وبيصنف التغطية (سوبر فاينال / مراجعات /
//      بعد الميدتيرم / ميدتيرم / فاينال / سوبر / منهج كامل) لأن Sky مش
//      مقسمة ترم أول/تاني أصلاً.
//   4) بيطلع SQL بس — INSERT للجديد، UPDATE للسعر/التغطية، و
//      UPDATE status='archived' للي اختفى من Sky. مفيش DELETE أبداً،
//      ومفيش كتابة مباشرة في الداتابيز من السكربت (مفيش باسورد هنا).
//      الـ SQL يتنفذ من Retool (الـ Resource "SheshKabab Supabase"
//      مربوطة أصلاً) أو من Supabase SQL Editor، بعد مراجعة الـ dry-run.
//
// التشغيل:
//   node sky-direct-sync.js live --existing existing.json --out sync.sql
//     existing.json: لستة الكورسات اللي عندك في شيش كباب (من Retool:
//     SELECT slug, title, price_cents FROM courses WHERE slug LIKE 'sky-%')
//     أو snapshot بنفس صيغة sky-sync.js. لو مفيش --existing، يطلع
//     snapshot حي بس من غير diff.
//   node sky-direct-sync.js diff --old snapshot-old.json --new snapshot-new.json --out sync.sql
//   node sky-direct-sync.js test
//     اختبار مدمج على عينة حقيقية (230 / 243 / 24 / 101) — شوف آخر الملف.
//
// ملاحظات صادقة:
//   - السحبة دي بتجيب أول مدرس لكل مادة (Sky بتعمل redirect من
//     /lessons/{subject} لـ /lessons/{subject}/{teacher}). العد اللي
//     طلع بالطريقة دي قبل كده كان 149 كورس حي. سحبة كاملة لكل المدرسين
//     محتاجة تكرار على كل مدرس في كل مادة — مش في السكربت ده.
//   - السنة (year) بتتاخد من الـ category (الفرقة الأولى..الرابعة).
//     الترم (term) بيبقى NULL إلا لو الاسم فيه "ترم أول/تاني" صراحةً —
//     Sky مش بتسجل ترم رقمي، فمش بنخمن.
//   - التغطية (coverage) ملهاش عمود في جدول courses، فبتتحط في
//     subtitle — ده توثيق للقرار، مش عمود جديد.
//   - السعر في Sky بالجنيه (150.00) وبيتحول لـ price_cents (15000).
//     لو العملة عندك مختلفة، راجع currency قبل التنفيذ.
//   - الـ INSERT بيفترض slug فريد (ON CONFLICT DO NOTHING). لو slug
//     مش unique في جدولك، شيل الـ ON CONFLICT وخلي الـ INSERT عادي
//     بعد ما تتأكد من الـ dry-run.
//
// --- نسخة Retool Workflow (نفس المنطق، من غير سيرفر) ----------------------
// في Retool (org zoll2، الـ Resource "SheshKabab Supabase" مربوطة):
//   1) Workflow جديد > Schedule trigger (يومي).
//   2) Block 1: JS Code — انسخ دوال cleanName / classifyCoverage /
//      parseYear / parseTerm من تحت، واعمل fetch لـ
//      https://sky.jesoorlms.com/lessons?page=1 بالـ headers دي:
//      { "X-Inertia": "true", "X-Inertia-Version": "<version>",
//        "X-Requested-With": "XMLHttpRequest" }
//      الـ version بيتجاب من صفحة /lessons نفسها (شوف getVersion تحت).
//      بعدين loop على الـ subjects واجمع الـ lessons. رجّع array.
//   3) Block 2: PostgreSQL query على resource "SheshKabab Supabase":
//      SELECT slug, title, price_cents FROM courses WHERE slug LIKE 'sky-%'
//   4) Block 3: JS Code — قارن Block 1 و Block 2 بنفس منطق diffSync
//      تحت، وطلع 3 arrays: toInsert / toUpdate / toArchive.
//   5) Block 4-6: PostgreSQL queries (أو Loop + query) تنفذ الـ SQL
//      اللي طلع من Block 3 — INSERT / UPDATE / UPDATE status='archived'.
//      مفيش DELETE، ومفيش باسوردات في الكود: الـ Resource فيها
//      الـ credentials أصلاً.
//   لو Workflow مش متاح في خطتك، نفس الـ SQL يتنفذ يدوياً من
//   Retool Query (SQL mode) أو Supabase SQL Editor.
// ============================================================================

const fs = require('fs');

const SKY_BASE = 'https://sky.jesoorlms.com';
const FALLBACK_VERSION = '1796128851';

// --- تنظيف وتصنيف الأسماء -------------------------------------------------
function cleanName(name) {
  return String(name || '')
    .replace(/[ـًٌٍَُِّْٰ]/g, '') // تشكيل وتطويل
    .replace(/\s+/g, ' ')
    .replace(/ميد\s*تيرم/g, 'ميدتيرم')
    .replace(/سوبر\s*فاينال/g, 'سوبر فاينال')
    .replace(/بعد\s*الميدتيرم/g, 'بعد الميدتيرم')
    .trim();
}

// ترتيب الفحص مهم: "سوبر فاينال" قبل "فاينال"، و"بعد الميدتيرم" قبل "ميدتيرم"
function classifyCoverage(name) {
  const n = cleanName(name);
  if (/سوبر فاينال/.test(n)) return 'سوبر فاينال';
  if (/مراجع/.test(n)) return 'مراجعات';
  if (/بعد الميدتيرم/.test(n)) return 'بعد الميدتيرم';
  if (/ميدتيرم/.test(n)) return 'ميدتيرم';
  if (/فاينال/.test(n)) return 'فاينال';
  if (/سوبر/.test(n)) return 'سوبر';
  if (/شرح المنهج|المنهج بالكامل|منهج كامل/.test(n)) return 'منهج كامل';
  return 'غير مصنف';
}

// الفرقة الأولى..الرابعة -> 1..4 (من الـ category بتاع Sky)
function parseYear(categoryName) {
  const n = cleanName(categoryName).replace(/[أإآ]/g, 'ا').replace(/ة/g, 'ه');
  if (/الاولي/.test(n)) return 1;
  if (/الثانيه/.test(n)) return 2;
  if (/الثالثه/.test(n)) return 3;
  if (/الرابعه/.test(n)) return 4;
  return null;
}

// الترم: رقم صريح بس، وإلا NULL — مش بنخمن من الميدتيرم/الفاينال
function parseTerm(name, categoryName) {
  const n = cleanName(`${name || ''} ${categoryName || ''}`);
  if (/ترم اول|الترم الاول/.test(n)) return 1;
  if (/ترم ثان|ترم تان|الترم الثان|الترم التان/.test(n)) return 2;
  return null;
}

function priceToCents(price) {
  if (price == null || price === '') return 0;
  const v = Math.round(parseFloat(String(price)) * 100);
  return Number.isFinite(v) ? v : 0;
}

// --- SQL helpers -----------------------------------------------------------
function sqlStr(v) {
  if (v == null) return 'NULL';
  return `'${String(v).replace(/'/g, "''")}'`;
}
function sqlNum(v) {
  return v == null ? 'NULL' : String(v);
}

// --- جلب Sky الحي -----------------------------------------------------------
async function getVersion() {
  try {
    const res = await fetch(`${SKY_BASE}/lessons?page=1`, {
      headers: { 'User-Agent': 'Mozilla/5.0' },
    });
    const html = await res.text();
    const m = html.match(/version[^0-9]{0,10}(\d{9,12})/);
    if (m) return m[1];
  } catch (_) { /* fallback */ }
  return FALLBACK_VERSION;
}

async function fetchInertiaJson(url, version) {
  const headers = {
    'X-Inertia': 'true',
    'X-Inertia-Version': version,
    'X-Requested-With': 'XMLHttpRequest',
    'User-Agent': 'Mozilla/5.0',
  };
  let res = await fetch(url, { headers });
  if (res.status === 409) {
    // نسخة Inertia اتغيرت — جيب الجديدة وحاول مرة واحدة
    const v2 = await getVersion();
    res = await fetch(url, { headers: { ...headers, 'X-Inertia-Version': v2 } });
  }
  if (!res.ok) throw new Error(`Sky ${url} -> HTTP ${res.status}`);
  return res.json();
}

function normalizeLesson(L, subjectName) {
  const id = Number(L.id);
  const teacher = L.teacher && L.teacher.name ? L.teacher.name : '';
  const subject = (L.subject && L.subject.name) || subjectName || '';
  const category = (L.category && L.category.name) || '';
  const price = L.discount_price != null && L.discount_price !== ''
    ? L.discount_price : L.price;
  return {
    sky_id: id,
    slug: `sky-${id}`,
    name_raw: L.name || '',
    name_clean: cleanName(L.name),
    subject,
    teacher,
    category,
    year: parseYear(category),
    term: parseTerm(L.name, category),
    coverage: classifyCoverage(L.name),
    price: price != null ? String(price) : '',
    price_cents: priceToCents(price),
    lectures_count: Array.isArray(L.lectures) ? L.lectures.length : null,
  };
}

async function fetchLiveSky() {
  const version = await getVersion();
  const lessonsPage = await fetchInertiaJson(`${SKY_BASE}/lessons?page=1`, version);
  const subjects = (lessonsPage.props && lessonsPage.props.subjects) || [];
  const byId = new Map();
  for (const s of subjects) {
    if (!s.url) continue;
    try {
      const page = await fetchInertiaJson(`${SKY_BASE}${s.url}`, version);
      const lessons = (page.props && page.props.lessons) || [];
      for (const L of lessons) {
        const c = normalizeLesson(L, s.name);
        if (c.sky_id && !byId.has(c.sky_id)) byId.set(c.sky_id, c);
      }
    } catch (e) {
      console.error(`تخطي المادة ${s.name}: ${e.message}`);
    }
  }
  return [...byId.values()].sort((a, b) => a.sky_id - b.sky_id);
}

// --- قراءة لستة شيش كباب الحالية -------------------------------------------
function readExisting(path) {
  const raw = JSON.parse(fs.readFileSync(path, 'utf8'));
  const list = Array.isArray(raw) ? raw : raw.courses || raw.data || [];
  return list.map((c) => {
    const slug = c.slug || (c.sky_id ? `sky-${c.sky_id}` : '');
    const m = slug.match(/^sky-(\d+)$/);
    return {
      sky_id: Number(c.sky_id || (m ? m[1] : 0)) || 0,
      slug,
      title: c.title || c.name_clean || c.name || '',
      price_cents: c.price_cents != null
        ? Number(c.price_cents)
        : priceToCents(c.discount_price ?? c.price),
      coverage: c.coverage || classifyCoverage(c.title || c.name || ''),
    };
  }).filter((c) => c.sky_id);
}

// --- المقارنة وتوليد SQL ----------------------------------------------------
function diffSync(live, existing) {
  const liveById = new Map(live.map((c) => [c.sky_id, c]));
  const exById = new Map(existing.map((c) => [c.sky_id, c]));
  const added = live.filter((c) => !exById.has(c.sky_id));
  const archived = existing.filter((c) => !liveById.has(c.sky_id));
  const changed = [];
  for (const c of live) {
    const o = exById.get(c.sky_id);
    if (!o) continue;
    const diffs = [];
    if (o.price_cents !== c.price_cents) diffs.push(`السعر ${o.price_cents} -> ${c.price_cents}`);
    if (o.coverage && o.coverage !== c.coverage) diffs.push(`التغطية ${o.coverage} -> ${c.coverage}`);
    if (cleanName(o.title) !== c.name_clean) diffs.push('الاسم اتغير');
    if (diffs.length) changed.push({ ...c, diffs });
  }
  return { added, archived, changed };
}

function toSql({ added, archived, changed }, liveIds) {
  const lines = [];
  lines.push('-- Sky -> SheshKabab sync SQL — راجع قبل التنفيذ، ومفيش DELETE هنا');
  lines.push(`-- generated_at: ${new Date().toISOString()}`);
  lines.push('-- 0) (مرة واحدة بس، لو لسه متعملتش) عمودين للتتبع:');
  lines.push('-- ALTER TABLE courses ADD COLUMN IF NOT EXISTS sky_id int, ADD COLUMN IF NOT EXISTS source text DEFAULT \'sky\';');
  lines.push('');
  lines.push(`-- 1) جديد: ${added.length} كورس`);
  for (const c of added) {
    lines.push(
      `INSERT INTO courses (slug, title, subtitle, instructor_name, subject, category, year, term, price_cents, currency, published, status, kind) VALUES (${sqlStr(c.slug)}, ${sqlStr(c.name_clean)}, ${sqlStr(c.coverage)}, ${sqlStr(c.teacher)}, ${sqlStr(c.subject)}, ${sqlStr(c.category)}, ${sqlNum(c.year)}, ${sqlNum(c.term)}, ${c.price_cents}, 'EGP', true, 'active', 'sky') ON CONFLICT (slug) DO NOTHING; -- sky_id=${c.sky_id} ${c.name_clean}`
    );
  }
  lines.push('');
  lines.push(`-- 2) اتغير: ${changed.length} كورس (سعر/تغطية/اسم)`);
  for (const c of changed) {
    lines.push(
      `UPDATE courses SET title = ${sqlStr(c.name_clean)}, subtitle = ${sqlStr(c.coverage)}, price_cents = ${c.price_cents}, status = 'active' WHERE slug = ${sqlStr(c.slug)}; -- ${c.diffs.join('، ')}`
    );
  }
  lines.push('');
  lines.push(`-- 3) اتشال من Sky: ${archived.length} كورس — أرشفة مش حذف`);
  for (const c of archived) {
    lines.push(
      `UPDATE courses SET status = 'archived' WHERE slug = ${sqlStr(c.slug)}; -- ${c.title || c.slug}`
    );
  }
  if (liveIds && liveIds.length) {
    lines.push('');
    lines.push('-- بديل آمن لـ (3): أرشف أي sky-* مش في السحبة الحية (نفس النتيجة):');
    lines.push(`-- UPDATE courses SET status = 'archived' WHERE slug LIKE 'sky-%' AND status = 'active' AND slug NOT IN (${liveIds.map((id) => `'sky-${id}'`).join(', ')});`);
  }
  lines.push('');
  return lines.join('\n');
}

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 2) args[argv[i]] = argv[i + 1];
  return args;
}

async function liveCmd(args) {
  const live = await fetchLiveSky();
  console.log(`Sky حي: ${live.length} كورس`);
  const out = { generated_at: new Date().toISOString().slice(0, 10), count: live.length, courses: live };
  if (args['--out-snapshot']) fs.writeFileSync(args['--out-snapshot'], JSON.stringify(out, null, 2));
  if (!args['--existing']) {
    console.log('مفيش --existing: دي السحبة الحية بس، من غير diff.');
    console.log(JSON.stringify(out, null, 2).slice(0, 2000));
    return;
  }
  const existing = readExisting(args['--existing']);
  const result = diffSync(live, existing);
  const sql = toSql(result, live.map((c) => c.sky_id));
  if (args['--out']) fs.writeFileSync(args['--out'], sql + '\n');
  console.log(`الملخص: جديد ${result.added.length}، اتغير ${result.changed.length}، أرشفة ${result.archived.length}`);
  console.log(sql);
}

function diffCmd(args) {
  const oldSnap = JSON.parse(fs.readFileSync(args['--old'], 'utf8'));
  const newSnap = JSON.parse(fs.readFileSync(args['--new'], 'utf8'));
  const oldList = (oldSnap.courses || oldSnap).map((c) => ({
    sky_id: Number(c.sky_id || c.id), slug: c.slug || `sky-${c.sky_id || c.id}`,
    title: c.name_clean || c.title || c.name || '',
    price_cents: c.price_cents != null ? Number(c.price_cents) : priceToCents(c.discount_price ?? c.price),
    coverage: c.coverage || classifyCoverage(c.name || c.title || ''),
  }));
  const newList = (newSnap.courses || newSnap).map((c) => ({
    sky_id: Number(c.sky_id || c.id), slug: c.slug || `sky-${c.sky_id || c.id}`,
    name_raw: c.name || c.name_raw || '', name_clean: c.name_clean || cleanName(c.name || ''),
    subject: c.subject || '', teacher: c.teacher || '', category: c.category || '',
    year: c.year ?? parseYear(c.category), term: c.term ?? parseTerm(c.name, c.category),
    coverage: c.coverage || classifyCoverage(c.name || ''),
    price: c.price != null ? String(c.price) : '',
    price_cents: c.price_cents != null ? Number(c.price_cents) : priceToCents(c.discount_price ?? c.price),
  }));
  const result = diffSync(newList, oldList);
  const sql = toSql(result, newList.map((c) => c.sky_id));
  if (args['--out']) fs.writeFileSync(args['--out'], sql + '\n');
  console.log(`الملخص: جديد ${result.added.length}، اتغير ${result.changed.length}، أرشفة ${result.archived.length}`);
  console.log(sql);
  return result;
}

// --- اختبار مدمج على عينة حقيقية --------------------------------------------
// قديم (عندك في شيش كباب): 24 موجود، 101 بسعر 150، 230 بسعر 150
// حي من Sky: 230 موجود، 243 جديد (سوبر فاينال 350)، 101 بسعر 200
// المتوقع: إضافة 243، أرشفة 24 (بيرجع 404 حي)، تغيير سعر 101
function testCmd() {
  const oldSnap = { courses: [
    { sky_id: 24, name: 'باقة سوبر فاينال محاسبه متوسطه', subject: 'محاسبه متوسطه', teacher: 'احمد فهمي', category: 'الفرقه الاولي', price: '550.00', coverage: 'سوبر فاينال' },
    { sky_id: 101, name: 'مقدمه في الإدارة', subject: 'مقدمه في الإدارة', teacher: 'ياسر صابر', category: 'الفرقه الاولي', price: '150.00' },
    { sky_id: 230, name: 'باقة ميد تيرم اتصالات تسويقيه', subject: 'اتصالات تسويقيه', teacher: 'مصطفي حسين', category: 'الفرقه الرابعه', price: '150.00' },
  ] };
  const newSnap = { courses: [
    { sky_id: 101, name: 'مقدمه في الإدارة', subject: 'مقدمه في الإدارة', teacher: 'ياسر صابر', category: 'الفرقه الاولي', price: '200.00' },
    { sky_id: 230, name: 'باقة ميد تيرم اتصالات تسويقيه', subject: 'اتصالات تسويقيه', teacher: 'مصطفي حسين', category: 'الفرقه الرابعه', price: '150.00' },
    { sky_id: 243, name: 'سوبر فاينال مقدمه في الإدارة', subject: 'مقدمه في الإدارة', teacher: 'ياسر صابر', category: 'الفرقه الاولي', price: '350.00' },
  ] };
  const fsTmpOld = '/tmp/sky-test-old.json';
  const fsTmpNew = '/tmp/sky-test-new.json';
  fs.writeFileSync(fsTmpOld, JSON.stringify(oldSnap));
  fs.writeFileSync(fsTmpNew, JSON.stringify(newSnap));
  return diffCmd({ '--old': fsTmpOld, '--new': fsTmpNew });
}

(async () => {
  const [cmd, ...rest] = process.argv.slice(2);
  const args = parseArgs(rest);
  try {
    if (cmd === 'live') await liveCmd(args);
    else if (cmd === 'diff') diffCmd(args);
    else if (cmd === 'test') testCmd();
    else console.log('الاستخدام:\n  node sky-direct-sync.js live --existing existing.json [--out sync.sql] [--out-snapshot snapshot.json]\n  node sky-direct-sync.js diff --old snapshot-old.json --new snapshot-new.json [--out sync.sql]\n  node sky-direct-sync.js test');
  } catch (e) {
    console.error('خطأ:', e.message);
    process.exit(1);
  }
})();
