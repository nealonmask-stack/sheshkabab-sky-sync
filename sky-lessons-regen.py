#!/usr/bin/env python3
"""Regenerate sky-lessons-plan.sql from the already-fetched sky-lessons-live JSON.
Use when classification rules change, without re-fetching all 156 courses.
Run: python3 sky-lessons-regen.py
"""
import json, os, re

BASE = os.path.dirname(os.path.abspath(__file__))
SNAP = os.path.join(BASE, "sky-live-2026-12-04.json")
IN_JSON = os.path.join(BASE, "sky-lessons-live-2026-12-04.json")
OUT_SQL = os.path.join(BASE, "sky-lessons-plan.sql")

def classify(src):
    if not src:
        return 'none'
    if 'player.mediadelivery.net' in src or 'iframe.mediadelivery.net' in src:
        return 'bunny'
    if 'b-cdn.net' in src and src.endswith('.m3u8'):
        return 'bunny'  # BunnyCDN direct HLS stream
    if 'youtu.be' in src or 'youtube.com' in src:
        return 'youtube'
    if 'drive.google.com' in src:
        return 'drive'
    return 'other'

def sql_esc(s):
    return str(s or '').replace("'", "''")

def main():
    snap = json.load(open(SNAP))
    courses = snap['courses']
    saved = json.load(open(IN_JSON))
    result = saved['courses']

    totals = {'lectures': 0, 'files': 0, 'bunny': 0, 'youtube': 0, 'drive': 0,
              'other': 0, 'lectures_no_files': 0, 'lectures_multi_files': 0,
              'extra_video_files': 0, 'failed': []}
    for cid, data in result.items():
        for lec in data.get('lectures', []):
            totals['lectures'] += 1
            files = lec.get('files', []) or []
            totals['files'] += len(files)
            if not files:
                totals['lectures_no_files'] += 1
            if len(files) > 1:
                totals['lectures_multi_files'] += 1
            vids = 0
            for f in files:
                f['kind'] = classify(f.get('src'))
                if f['kind'] == 'bunny':
                    totals['bunny'] += 1; vids += 1
                elif f['kind'] == 'youtube':
                    totals['youtube'] += 1; vids += 1
                elif f['kind'] == 'drive':
                    totals['drive'] += 1
                else:
                    totals['other'] += 1
            if vids > 1:
                totals['extra_video_files'] += vids - 1
        if data.get('error'):
            totals['failed'].append(int(cid))
    json.dump({'generated_at': '2026-12-04', 'version': saved.get('version'),
               'courses': result}, open(IN_JSON, 'w'), ensure_ascii=False)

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
    lines.append("--   Sky videos are mostly BunnyCDN embeds (player.mediadelivery.net/play/...).")
    lines.append("--   This plan uses video_source='bunny' and video_url=<Bunny embed URL> for them,")
    lines.append("--   because 'youtube' would be wrong for a Bunny player. If the frontend only")
    lines.append("--   recognises 'youtube', it must be taught 'bunny' (or the embed URL stored")
    lines.append("--   elsewhere) before these lessons will play.")
    lines.append("--   Two exceptions found live: a few lectures are YouTube lives (youtu.be) —")
    lines.append("--   those use video_source='youtube' with the youtu.be URL; and a few are")
    lines.append("--   Bunny direct HLS streams (*.b-cdn.net/*.m3u8) — those use video_source='bunny'.")
    lines.append("--   Lectures whose only file is a Drive book get a lesson with video_source=NULL,")
    lines.append("--   video_url=NULL plus an attachment row for the Drive file. Extra video files")
    lines.append("--   beyond the first per lecture are NOT inserted (attachments are Drive-only by")
    lines.append("--   design) and are listed in comments below where they occur.")
    lines.append("--   10 live courses (231, 270, 271, 284-290) return 0 lectures on Sky itself")
    lines.append("--   (verified live 2026-12-04) — they get a chapter but no lessons.")
    lines.append("--")
    lines.append("-- IDEMPOTENCY: every statement is guarded with NOT EXISTS on the natural key")
    lines.append("--   (chapter: course_id + order 0; lesson: chapter_id + order; attachment:")
    lines.append("--   lesson_id + name), so re-running the file inserts nothing twice.")
    lines.append("--   No DELETE anywhere in this file. No prices are touched.")
    lines.append("--   Chapter/lesson/attachment ids are gen_random_uuid() (pgcrypto).")
    lines.append("--   Run in a transaction and check row counts after each section.")
    lines.append("")
    lines.append(f"-- TOTALS (live, 2026-12-04): courses={len(courses)} lectures={totals['lectures']} "
                 f"files={totals['files']} bunny_video={totals['bunny']} youtube_video={totals['youtube']} "
                 f"drive_files={totals['drive']} other={totals['other']} "
                 f"lectures_no_files={totals['lectures_no_files']} "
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
        if not lecs:
            lines.append(f"-- NOTE sky-{cid}: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.")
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
            yt_files = [f for f in files if f['kind'] == 'youtube']
            drive_files = [f for f in files if f['kind'] == 'drive']
            other_files = [f for f in files if f['kind'] not in ('bunny', 'youtube', 'drive')]
            video_files = bunny_files + yt_files
            video = video_files[0] if video_files else None
            for extra in video_files[1:]:
                lines.append(f"-- NOTE sky-{cid} lecture pos {pos}: extra video file skipped "
                             f"(attachments are Drive-only): {extra.get('name')} (file id {extra.get('id')}, {extra['kind']})")
            for o in other_files:
                lines.append(f"-- NOTE sky-{cid} lecture pos {pos}: file with no usable URL skipped: "
                             f"{o.get('name')} (file id {o.get('id')}, kind {o['kind']})")
            if video:
                vsrc = "'bunny'" if video['kind'] == 'bunny' else "'youtube'"
                vurl_sql = f"'{sql_esc(video['src'])}'"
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
    print("TOTALS:", json.dumps(totals, ensure_ascii=False))
    print(f"Wrote {OUT_SQL} ({len(lines)} lines)")

if __name__ == '__main__':
    main()
