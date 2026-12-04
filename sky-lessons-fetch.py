#!/usr/bin/env python3
"""Fetch Sky lessons for all 156 live courses and generate sky-lessons-plan.sql.
Read-only against Sky; NO DB writes. Run: python3 sky-lessons-fetch.py
Outputs:
  sky-lessons-live-2026-12-04.json  (fetched lectures/files per course)
  sky-lessons-plan.sql              (SQL template, subquery lookups by slug)
"""
import json, re, html as h, time, urllib.request, urllib.error, os

BASE = os.path.dirname(os.path.abspath(__file__))
SNAP = os.path.join(BASE, "sky-live-2026-12-04.json")
OUT_JSON = os.path.join(BASE, "sky-lessons-live-2026-12-04.json")
OUT_SQL = os.path.join(BASE, "sky-lessons-plan.sql")

def get(url, inertia=False, version=None):
    headers = {'User-Agent': 'Mozilla/5.0'}
    if inertia:
        headers['X-Inertia'] = 'true'
        headers['X-Inertia-Version'] = str(version)
        headers['X-Requested-With'] = 'XMLHttpRequest'
    req = urllib.request.Request(url, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, r.read().decode('utf-8', errors='ignore')
    except urllib.error.HTTPError as e:
        try:
            return e.code, e.read().decode('utf-8', errors='ignore')
        except Exception:
            return e.code, ''
    except Exception as e:
        return None, str(e)

def extract_src(embed_code):
    if not embed_code:
        return None
    m = re.search(r'src="([^"]+)"', embed_code)
    return m.group(1) if m else None

def classify(src):
    if not src:
        return 'none'
    if 'player.mediadelivery.net' in src or 'iframe.mediadelivery.net' in src:
        return 'bunny'
    if 'b-cdn.net' in src and src.endswith('.m3u8'):
        return 'bunny'  # BunnyCDN direct HLS stream, not an embed iframe
    if 'youtu.be' in src or 'youtube.com' in src:
        return 'youtube'  # live / YouTube video link
    if 'drive.google.com' in src:
        return 'drive'
    return 'other'

def fetch_version():
    st, txt = get('https://sky.jesoorlms.com/lessons?page=1')
    m = re.search(r'data-page="([^"]+)"', txt, re.S)
    d = json.loads(h.unescape(m.group(1)))
    return d.get('version')

def sql_esc(s):
    return str(s or '').replace("'", "''")

def main():
    snap = json.load(open(SNAP))
    courses = snap['courses']
    version = fetch_version()
    print("inertia version:", version, "courses:", len(courses), flush=True)

    result = {}
    totals = {'lectures': 0, 'files': 0, 'bunny': 0, 'drive': 0, 'other': 0,
              'lectures_no_files': 0, 'lectures_multi_files': 0, 'extra_bunny_files': 0,
              'failed': []}
    for i, c in enumerate(courses):
        cid = c['sky_id']
        lectures = None
        for attempt in range(3):
            st, txt = get(f'https://sky.jesoorlms.com/lessons/{cid}', inertia=True, version=version)
            if st == 409:
                version = fetch_version()
                print(f"  {cid}: 409, refreshed version {version}, retrying", flush=True)
                continue
            if st == 200:
                try:
                    d = json.loads(txt)
                    lesson = d['props'].get('lesson', {}) or {}
                    lectures = lesson.get('lectures', []) or []
                    break
                except Exception as e:
                    print(f"  {cid}: parse error {e}", flush=True)
            else:
                print(f"  {cid}: http {st} attempt {attempt+1}", flush=True)
            time.sleep(1)
        if lectures is None:
            totals['failed'].append(cid)
            result[str(cid)] = {'sky_id': cid, 'name': c.get('name_clean'), 'error': 'fetch_failed', 'lectures': []}
            continue
        lec_list = []
        for lec in lectures:
            files = []
            for f in lec.get('files', []) or []:
                src = extract_src(f.get('embed_code')) or f.get('url')
                files.append({
                    'id': f.get('id'), 'name': f.get('name'),
                    'file_type': f.get('file_type'), 'access_type': f.get('access_type'),
                    'src': src, 'kind': classify(src),
                    'download_url': f.get('download_url'),
                })
            lec_list.append({'id': lec.get('id'), 'name': lec.get('name'),
                             'position': lec.get('position'), 'files': files})
            totals['lectures'] += 1
            totals['files'] += len(files)
            if not files:
                totals['lectures_no_files'] += 1
            if len(files) > 1:
                totals['lectures_multi_files'] += 1
            for fi, f in enumerate(files):
                if f['kind'] == 'bunny':
                    totals['bunny'] += 1
                    if fi > 0:
                        totals['extra_bunny_files'] += 1
                elif f['kind'] == 'drive':
                    totals['drive'] += 1
                else:
                    totals['other'] += 1
        result[str(cid)] = {'sky_id': cid, 'name': c.get('name_clean'), 'lectures': lec_list}
        if (i + 1) % 20 == 0:
            print(f"  fetched {i+1}/{len(courses)} courses, lectures so far {totals['lectures']}", flush=True)
            json.dump({'generated_at': '2026-12-04', 'version': version, 'courses': result},
                      open(OUT_JSON, 'w'), ensure_ascii=False)
    json.dump({'generated_at': '2026-12-04', 'version': version, 'courses': result},
              open(OUT_JSON, 'w'), ensure_ascii=False)
    print("TOTALS:", json.dumps(totals, ensure_ascii=False), flush=True)

    # ---- SQL generation ----
    lines = []
    lines.append("-- sky-lessons-plan.sql — Sky lessons/chapters/attachments import for SheshKabab")
    lines.append("-- Generated 2026-12-04 from live Sky data. READ-ONLY plan: DO NOT run blindly.")
    lines.append("-- Source: https://sky.jesoorlms.com/lessons/{id} (Inertia JSON, no login needed).")
    lines.append("--")
    lines.append("-- MAPPING (SheshKabab schema, from Retool read-only inspection):")
    lines.append("--   courses:  one row per Sky course already inserted as slug='sky-{id}' (156 rows).")
    lines.append("--   chapters: ONE chapter per course, title = course title, \"order\" = 0,")
    lines.append("--             course_id looked up by slug: (SELECT id FROM courses WHERE slug='sky-{id}').")
    lines.append("--   lessons:  ONE lesson per Sky lecture, title = lecture name, \"order\" = lecture position,")
    lines.append("--             chapter_id looked up by course slug + chapter \"order\"=0,")
    lines.append("--             duration_seconds=0, is_preview=false, video_object_path=NULL, status='active'.")
    lines.append("--   attachments: ONLY for non-video files (Google Drive books/summaries).")
    lines.append("--             kind='link', object_path='', source='external', size_bytes=0,")
    lines.append("--             url = the Drive link from the file's embed_code, lesson looked up by")
    lines.append("--             course slug + chapter order 0 + lesson \"order\" (lecture position).")
    lines.append("--")
    lines.append("-- VIDEO DECISION — CONFIRM WITH THE USER BEFORE RUNNING:")
    lines.append("--   Existing SheshKabab lessons use video_source='youtube' with YouTube watch URLs.")
    lines.append("--   Sky videos are BunnyCDN embeds (player.mediadelivery.net/play/...).")
    lines.append("--   This plan uses video_source='bunny' and video_url=<Bunny embed URL> for them,")
    lines.append("--   because 'youtube' would be wrong for a Bunny player. If the frontend only")
    lines.append("--   recognises 'youtube', it must be taught 'bunny' (or the embed URL stored")
    lines.append("--   elsewhere) before these lessons will play. Lectures whose only file is a")
    lines.append("--   Drive book get a lesson with video_source=NULL, video_url=NULL plus an")
    lines.append("--   attachment row for the Drive file. Extra Bunny files beyond the first per")
    lines.append("--   lecture are NOT inserted (attachments are Drive-only by design) and are")
    lines.append("--   listed in comments below where they occur.")
    lines.append("--")
    lines.append("-- IDEMPOTENCY: every statement is guarded with NOT EXISTS on the natural key")
    lines.append("--   (chapter: course_id + order 0; lesson: chapter_id + order; attachment:")
    lines.append("--   lesson_id + name), so re-running the file inserts nothing twice.")
    lines.append("--   No DELETE anywhere in this file. No prices are touched.")
    lines.append("--   Chapter/lesson/attachment ids are gen_random_uuid() (pgcrypto).")
    lines.append("--   Run in a transaction and check row counts after each section.")
    lines.append("")
    lines.append(f"-- TOTALS (live, 2026-12-04): courses={len(courses)} lectures={totals['lectures']} "
                 f"files={totals['files']} bunny_video={totals['bunny']} drive_files={totals['drive']} "
                 f"other={totals['other']} lectures_no_files={totals['lectures_no_files']} "
                 f"lectures_multi_files={totals['lectures_multi_files']} failed={totals['failed']}")
    lines.append("")

    for c in courses:
        cid = c['sky_id']
        slug = f"sky-{cid}"
        cname = c.get('name_clean') or c.get('name_raw') or ''
        data = result.get(str(cid), {})
        lecs = data.get('lectures', [])
        lines.append(f"-- ===== sky-{cid}: {cname} ({len(lecs)} lectures) =====")
        if data.get('error'):
            lines.append(f"-- !! FETCH FAILED for sky-{cid}, skipped (retry this course separately).")
            lines.append("")
            continue
        # chapter
        lines.append(
            "INSERT INTO chapters (id, course_id, title, description, \"order\", created_at)\n"
            f"SELECT gen_random_uuid(), c.id, '{sql_esc(cname)}', NULL, 0, now()\n"
            f"FROM courses c WHERE c.slug='{slug}'\n"
            "AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch.\"order\" = 0);"
        )
        for lec in lecs:
            pos = lec.get('position')
            lname = lec.get('name') or ''
            files = lec.get('files', []) or []
            bunny_files = [f for f in files if f['kind'] == 'bunny']
            drive_files = [f for f in files if f['kind'] == 'drive']
            other_files = [f for f in files if f['kind'] not in ('bunny', 'drive')]
            video = bunny_files[0] if bunny_files else None
            if len(bunny_files) > 1:
                for extra in bunny_files[1:]:
                    lines.append(f"-- NOTE sky-{cid} lecture pos {pos}: extra Bunny video file skipped "
                                 f"(attachments are Drive-only): {extra.get('name')} (file id {extra.get('id')})")
            if other_files:
                for o in other_files:
                    lines.append(f"-- NOTE sky-{cid} lecture pos {pos}: file with no usable URL skipped: "
                                 f"{o.get('name')} (file id {o.get('id')}, kind {o['kind']})")
            if video:
                vurl = sql_esc(video['src'])
                vsrc = "'bunny'"
                vurl_sql = f"'{vurl}'"
            else:
                vsrc = "NULL"
                vurl_sql = "NULL"
            lines.append(
                "INSERT INTO lessons (id, chapter_id, title, description, \"order\", duration_seconds, "
                "is_preview, video_object_path, video_source, video_url, status, created_at)\n"
                f"SELECT gen_random_uuid(), ch.id, '{sql_esc(lname)}', NULL, {pos}, 0, false, NULL, {vsrc}, {vurl_sql}, 'active', now()\n"
                "FROM chapters ch JOIN courses c ON c.id = ch.course_id\n"
                f"WHERE c.slug='{slug}' AND ch.\"order\" = 0\n"
                f"AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l.\"order\" = {pos});"
            )
            for df in drive_files:
                durl = df.get('src')
                if not durl:
                    lines.append(f"-- NOTE sky-{cid} lecture pos {pos}: Drive file '{df.get('name')}' has no URL, skipped.")
                    continue
                lines.append(
                    "INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)\n"
                    f"SELECT gen_random_uuid(), l.id, '{sql_esc(df.get('name'))}', 'link', '', 'external', '{sql_esc(durl)}', 0, now()\n"
                    "FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id\n"
                    f"WHERE c.slug='{slug}' AND ch.\"order\" = 0 AND l.\"order\" = {pos}\n"
                    f"AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = '{sql_esc(df.get('name'))}');"
                )
        lines.append("")
    open(OUT_SQL, 'w').write("\n".join(lines))
    print(f"Wrote {OUT_SQL} ({len(lines)} lines)", flush=True)

if __name__ == '__main__':
    main()
