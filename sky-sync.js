// sky-sync.js — Sky JesoorLMS: فرّق الجديد من القديم من غير ما يتلخبطوا
// الفكرة: كل سحبة من Sky بتتسجل snapshot بالـ sky_id، والسحبة الجديدة
// بتتقارن باللي قبلها. اللي اختفى بيتأرشف (مش بيتمسح)، والجديد بيتسجل
// بتاريخ أول مرة شفناه، واللي اتغير سعره أو عدد محاضراته بيظهر في الـ diff.
// التشغيل (Node 20+, من غير أي مكتبات):
//   node sky-sync.js snapshot --in courses.json --out snapshot-2026-12-04.json
//   node sky-sync.js diff --old snapshot-2026-12-03.json --new snapshot-2026-12-04.json
// ملاحظة: التصنيف مبني على أسماء الكورسات اللي شفناها على Sky نفسه
// (ميدتيرم / فاينال / سوبر فاينال / مراجعات...)، مش على ترم أول/تاني،
// لأن Sky مش مقسمة كده أصلاً.

const fs = require('fs');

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

function readCourses(path) {
  const raw = JSON.parse(fs.readFileSync(path, 'utf8'));
  const list = Array.isArray(raw) ? raw : raw.courses || raw.data || [];
  return list;
}

function buildSnapshot(courses, seenAt) {
  const byId = new Map();
  for (const c of courses) {
    const id = Number(c.id);
    if (!id || byId.has(id)) continue; // الـ ID الرقمي بتاع Sky هو المفتاح، مش الاسم
    byId.set(id, {
      sky_id: id,
      name_raw: c.name || '',
      name_clean: cleanName(c.name),
      subject: c.subject || '',
      teacher: c.teacher || '',
      category: c.category || '',
      price: c.price != null ? String(c.price) : '',
      discount_price: c.discount_price != null ? String(c.discount_price) : '',
      coverage: classifyCoverage(c.name),
      lectures_count: c.lectures_count ?? (Array.isArray(c.lectures) ? c.lectures.length : 0),
      files_count: c.files_count ?? 0,
      first_seen: seenAt,
      last_seen: seenAt,
      status: 'active',
    });
  }
  return [...byId.values()].sort((a, b) => a.sky_id - b.sky_id);
}

function snapshotCmd(args) {
  const inPath = args['--in'];
  const outPath = args['--out'] || `snapshot-${new Date().toISOString().slice(0, 10)}.json`;
  const prevPath = args['--prev'];
  if (!inPath) throw new Error('لازم --in courses.json');
  const seenAt = new Date().toISOString().slice(0, 10);
  const snap = buildSnapshot(readCourses(inPath), seenAt);
  // حافظ على first_seen القديم لو الكورس كان موجود قبل كده
  if (prevPath && fs.existsSync(prevPath)) {
    const prev = JSON.parse(fs.readFileSync(prevPath, 'utf8'));
    const prevById = new Map((prev.courses || prev).map((c) => [c.sky_id, c]));
    for (const c of snap) {
      if (prevById.has(c.sky_id)) c.first_seen = prevById.get(c.sky_id).first_seen || c.first_seen;
    }
  }
  fs.writeFileSync(outPath, JSON.stringify({ generated_at: seenAt, count: snap.length, courses: snap }, null, 2));
  console.log(`snapshot: ${snap.length} كورس -> ${outPath}`);
  const byCoverage = {};
  for (const c of snap) byCoverage[c.coverage] = (byCoverage[c.coverage] || 0) + 1;
  console.log('التغطية:', byCoverage);
}

function diffCmd(args) {
  const oldSnap = JSON.parse(fs.readFileSync(args['--old'], 'utf8'));
  const newSnap = JSON.parse(fs.readFileSync(args['--new'], 'utf8'));
  const oldList = oldSnap.courses || oldSnap;
  const newList = newSnap.courses || newSnap;
  const oldById = new Map(oldList.map((c) => [c.sky_id, c]));
  const newById = new Map(newList.map((c) => [c.sky_id, c]));

  const added = newList.filter((c) => !oldById.has(c.sky_id));
  const archived = oldList.filter((c) => !newById.has(c.sky_id)); // اتشال من المنصة: أرشيف مش حذف
  const changed = [];
  for (const c of newList) {
    const o = oldById.get(c.sky_id);
    if (!o) continue;
    const diffs = [];
    if (String(o.price) !== String(c.price) || String(o.discount_price) !== String(c.discount_price)) diffs.push(`السعر ${o.price}/${o.discount_price} -> ${c.price}/${c.discount_price}`);
    if (o.coverage !== c.coverage) diffs.push(`التغطية ${o.coverage} -> ${c.coverage}`);
    if (o.lectures_count !== c.lectures_count) diffs.push(`المحاضرات ${o.lectures_count} -> ${c.lectures_count}`);
    if (o.name_clean !== c.name_clean) diffs.push(`الاسم اتغير`);
    if (diffs.length) changed.push({ sky_id: c.sky_id, name: c.name_clean, teacher: c.teacher, diffs });
  }
  const result = {
    added: added.map((c) => ({ sky_id: c.sky_id, name: c.name_clean, teacher: c.teacher, subject: c.subject, coverage: c.coverage, price: c.price })),
    archived: archived.map((c) => ({ sky_id: c.sky_id, name: c.name_clean, teacher: c.teacher, subject: c.subject, coverage: c.coverage })),
    changed,
    summary: { old_count: oldList.length, new_count: newList.length, added: added.length, archived: archived.length, changed: changed.length },
  };
  console.log(JSON.stringify(result, null, 2));
  return result;
}

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 2) args[argv[i]] = argv[i + 1];
  return args;
}

const [cmd, ...rest] = process.argv.slice(2);
try {
  if (cmd === 'snapshot') snapshotCmd(parseArgs(rest));
  else if (cmd === 'diff') diffCmd(parseArgs(rest));
  else console.log('الاستخدام:\n  node sky-sync.js snapshot --in courses.json [--out snapshot.json] [--prev snapshot-old.json]\n  node sky-sync.js diff --old snapshot-old.json --new snapshot-new.json');
} catch (e) {
  console.error('خطأ:', e.message);
  process.exit(1);
}
