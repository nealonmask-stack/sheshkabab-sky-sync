# sheshkabab-sky-sync

Syncing courses from **Sky JesoorLMS** into **SheshKabab** — live course list, lessons
(chapters / lessons / attachments) import, and how to detect and add new courses and
videos in the future.

- Repository: https://github.com/nealonmask-stack/sheshkabab-sky-sync
- All work described here was done on **2026-12-04** (Africa/Cairo timezone, EET, UTC+2).
- No login is needed to read Sky. No server, no cron job, no scheduler is involved in
  this sync: the scripts below only **generate SQL**. The SQL is reviewed and then run
  by a human in Retool against the SheshKabab Supabase database.
- **This repo contains no passwords, tokens, API keys, or credentials of any kind.**
  The database password is entered by the owner directly in Retool and is never stored
  here. See [Security](#15-security).

## Contents

1. [What this repo is](#1-what-this-repo-is)
2. [SheshKabab — the destination](#2-sheshkabab--the-destination)
3. [Sky JesoorLMS — the source](#3-sky-jesoorlms--the-source)
4. [How the Sky course listing works](#4-how-the-sky-course-listing-works)
5. [How a Sky course detail page works](#5-how-a-sky-course-detail-page-works)
6. [SheshKabab database schema](#6-sheshkabab-database-schema)
7. [Sync rules](#7-sync-rules)
8. [What was actually done on 2026-12-04](#8-what-was-actually-done-on-2026-12-04)
9. [How to detect new courses and new videos](#9-how-to-detect-new-courses-and-new-videos)
10. [How to add them](#10-how-to-add-them)
11. [Verification checklist](#11-verification-checklist)
12. [Known limitations and open questions](#12-known-limitations-and-open-questions)
13. [Next: Ta3leem](#13-next-ta3leem)
14. [Files in this repo](#14-files-in-this-repo)
15. [Security](#15-security)
16. [Reproducibility notes](#16-reproducibility-notes)

---

## 1. What this repo is

SheshKabab is the owner's own course platform (Faculty of Commerce). Courses from two
external platforms are added to it: **Sky JesoorLMS** ("Sky Academy") and **Ta3leem
Online**. This repo documents the Sky half, end to end, so that a stranger can
reproduce it:

- how Sky exposes its course list and its videos without any login,
- the exact SheshKabab database schema the data lands in,
- the rules the sync follows (key by Sky ID, never delete, no prices),
- what was published on 2026-12-04 and with what counts,
- how to notice the next new course or new video Sky releases, and how to add it.

The owner's requirements, in his own words, were: keep only this year's courses
current and up to date; anything new Sky releases should be added promptly, without
delay; old courses should be archived rather than left sitting there; and the sync
must be **direct**, with nothing depending on any server ("I don't want anything that
depends on any server, I want everything to work normally"). Two earlier proposals
were rejected by him for that reason: running the sync on an EC2 server, and running
it as a Retool Workflow / Heroku-API scheduler. This repo therefore contains scripts
that run on a laptop and produce SQL — nothing that needs a server to stay alive.

## 2. SheshKabab — the destination

- Main site: https://sheshkabab.tech (Cloudflare Workers)
- Admin panel: https://admin.sheshkabab.tech (Cloudflare Workers, Clerk login)
- API: https://shesha-kabab-api-1c34c1f47326.herokuapp.com (Heroku Basic, us-east)
- Database: Supabase PostgreSQL, us-east-1. Project ref `eqairhganagkrlpfnqle`.
  The database was migrated from Neon to Supabase on 2026-06-26 because the Neon
  free tier ran out of compute hours; the Supabase free tier is always-on.
- Code: private GitHub repo `ispottu-tech/SheshaKabab` (not this repo). Edits are
  made via the GitHub API directly, not local git push. Frontend is React + Vite +
  Tailwind (`artifacts/shesha-kabab`), API is Express + Drizzle (`artifacts/api-server`),
  admin panel is Cloudflare Workers (`artifacts/admin-panel`), shared code and the
  Drizzle schema live in `lib/` (`lib/db/src/schema/`, migrations in
  `lib/db/migrations/`), bots and sync scripts live in `scripts/`.
- Telegram bots: `scripts/telegram-bot.cjs` monitors EduLens (`@edusheshabot`) and
  `scripts/sky-bot.cjs` monitors Sky Academy (`@skyaccadmeybot`). The bots scrape,
  compare against the database, and alert the admin about new items; actual course
  import is done by admin Telegram commands. Whether `sky-bot` is currently running
  was asked on 2026-12-04 and was not answered — it is still unknown.
- Admin panel notes from the project README: the admin panel uses `VITE_API_URL`
  at build time (in `artifacts/admin-panel/package.json`, pointing at the Heroku
  API URL); instructor photos are mapped in
  `artifacts/shesha-kabab/src/components/site/CourseCard.tsx` and must match the
  database instructor names exactly; do not use `tracking-tight` on Arabic text;
  years 3 and 4 require a department / شعبة (the YearSwitcher sends to onboarding);
  the root `wrangler.toml` with `not_found_handling = "single-page-application"`
  must not be deleted.
- Admin dashboard as seen on 2026-12-04 (signed in): Students 13, Courses 373,
  Subscriptions 331, Lessons 3,753, Issued codes 24, Activated codes 15, Blocked
  accounts 0, Activation rate 63%. The Courses page showed "30 of 30 courses", all
  Published, from sources EduLens and Sky plus a few free-learning courses, with
  search, filters (status, section, source), tabs for Courses / Archive, an archive
  action per course, and a "New course" button. The 373 vs 30 difference is that
  373 includes the archive; 30 were the currently published ones at that time.
- Retool (used to run the SQL in this project): org https://zoll2.retool.com, paid
  plan. The PostgreSQL resource is named **"SheshKabab Supabase"**
  (https://zoll2.retool.com/resources/c2b4bbb2-6b8b-4f6a-93b1-e5008f1b51a2),
  transaction pooler host `aws-1-us-east-1.pooler.supabase.com`, port `6543`,
  database `postgres`, username `postgres.eqairhganagkrlpfnqle`, SSL/TLS on,
  verification mode "Skip CA Certificate verification". The password was entered
  by the owner himself in Retool; "Test connection" succeeded on 2026-12-04.
  The work was done in an Untitled draft app in that org, using query1 (SQL via
  the SheshKabab Supabase resource), query2 (REST via a temporary "Sky Site Temp"
  resource), query3 (JavaScript Inertia parser), and temporary app variables
  (`lessonsJson`, `skyContentJson`) holding the fetched lists. Retool is a
  review/archiving dashboard that connects directly to Supabase; it is **not** a
  transfer/sync tool by itself — the sync logic still has to run somewhere, and
  here that "somewhere" is the scripts in this repo, run by hand.

## 3. Sky JesoorLMS — the source

- Site: https://sky.jesoorlms.com/?tenant=sky
- Stack: Laravel + Inertia.js, multi-tenant (`tenant=sky`).
- The owner's old scraped data files (described in documentation he sent on
  2026-12-04; the files themselves were never uploaded) were: `courses.json`
  with 109 courses, `all_video_urls.json` with 912 video/file URLs,
  `subjects.json` with 24 subjects, `teachers.json` with 8 teachers,
  `packages.json` with 12 packages, plus `categories.json` and
  `api_routes.json` with 504 routes.
- **No login is needed.** Course listings and video embed URLs are effectively
  unprotected. Verified live on 2026-12-04: the course detail page returns HTTP
  200 with `auth user: null`, `is_purchased: false`, `can_access: false`, yet
  the public page props still contain the full lectures/files, including a file
  with `access_type: 'premium'` whose `embed_code` contains a Bunny player URL —
  and that embed URL itself returns HTTP 200.
- Video patterns from the owner's documentation: BunnyCDN embed
  `https://iframe.mediadelivery.net/play/600023/{VIDEO_ID}`, download
  `https://vz-fc0882bc-9c4.b-cdn.net/{VIDEO_ID}/play_720p.mp4`, library `600023`;
  PDFs via Google Drive. In the live fetches on 2026-12-04 the embeds actually
  used `https://player.mediadelivery.net/play/{LIBRARY_ID}/{GUID}` (libraries
  `765106`, `763352`, …), so the fetcher must read the URL out of the
  `embed_code`, not construct it from the documented pattern.
- Old course 24 from the owner's old file no longer exists live: `GET /courses/24`
  returned HTTP 404 on 2026-12-04.

## 4. How the Sky course listing works

Verified live on 2026-12-04 with plain `curl` from a VM (no browser, no login):

1. `GET https://sky.jesoorlms.com/register/categories` → HTTP 200. Data includes
   جامعة حلوان (Helwan University), جامعة القاهرة (Cairo University), etc.
2. `GET https://sky.jesoorlms.com/lessons?page=1` as HTML → HTTP 200 (~1.3 MB).
   As Inertia JSON **without** the correct `X-Inertia-Version` header it returns
   HTTP **409 with 0 bytes** — that is an Inertia version conflict, not a
   protection or a block.
3. The Inertia version is embedded in the page. On 2026-12-04 it was
   `1796128851`. With headers `X-Inertia-Version: 1796128851`,
   `X-Inertia: true`, and `X-Requested-With: XMLHttpRequest`, the same URL
   returns HTTP 200 (~870 KB) of Inertia JSON. **Always fetch the current
   version from the `/lessons` HTML first** (the scripts in this repo do this
   and fall back to `1796128851`), and retry once on 409.
4. The `/lessons` page component is `Student/Theme1/CoursesBrowse/Subjects`,
   with props `subjects` = **40 subjects** (not courses directly). Each subject
   has a URL like `/lessons/{subject-slug}`, which 302-redirects to
   `/lessons/{subject-slug}/{teacher-slug}`, whose component is
   `SubjectTeacherLessons` with a lessons list.
5. **Coverage of our crawl: first teacher per subject only.** For each of the 40
   subjects we followed it to its first teacher and collected that teacher's
   lessons. In the 2026-12-04 insert run all 40 subjects had exactly 1 teacher
   (`teachers_count: 1`), so nothing was missed by that shortcut on that day —
   but a full crawl of every teacher per subject has never been done, and if a
   subject ever gains a second teacher, the first-teacher-only crawl will miss
   that teacher's courses.
6. Live course counts found on 2026-12-04:
   - Morning crawl over the 40 subjects: **149** unique course IDs.
   - Full run of the sync script ~21:17–21:31 EET: **156** live courses, IDs
     **133–290**. The 149 vs 156 difference is likely new listings or redirect
     variation between runs.
   - IDs 133–290 span 158 numbers, but **233 and 265 are not live**, leaving
     exactly 156.
   - Year split (year = الفرقة, from the category — see §7): year 1: 41,
     year 2: 37, year 3: 25, year 4: 53. No null years.
   - Coverage split in that snapshot: سوبر 34, سوبر فاينال 33, غير مصنف 30,
     ميدتيرم 27, فاينال 25, مراجعات 7.
7. **Sky does not split courses by term 1 / term 2.** The split in the listings
   is midterm vs final. The same subject and teacher can have up to 5 overlapping
   listings with different prices — e.g. مقدمه في الإدارة by ياسر صابر: regular
   after-midterm 150, final 200, midterm bundle 150, super final 350, super 250 —
   and spelling is inconsistent, so the name alone is never enough to tell new
   from old. **Do not infer age from ID order**: in that example the final was
   ID 238 while the regular was ID 243.
8. **Category vs subject.** In Sky data the **category is the الفرقة (year)**
   and determines the year, while the **subject is separate** (e.g. محاسبة
   التكاليف). Course 230 is "باقة ميد تيرم اتصالات تسويقيه", Sky price 150.00,
   4 lectures, first lecture id 1621.
9. Sky shows **no dates** on courses, so "this year's courses" cannot be proven
   from Sky alone. "Live" in this repo always means "listed on Sky right now".

## 5. How a Sky course detail page works

`GET https://sky.jesoorlms.com/lessons/{id}` (e.g. `/lessons/230`) as Inertia JSON:

- HTTP 200, component `LessonView`, `auth user: null`, `is_purchased: false`,
  `can_access: false` — and still the full lecture/file list in the props.
- Each lecture has: `id`, `name`, `position`, and `files[]`.
- Each file has: `id`, `name`, `file_type`, `access_type` (e.g. `premium`),
  `embed_code` (contains the video player URL), `embed_url`, `url`
  (often `null` for Drive files), `download_url` (often `null`).
- **Classification must be by embed domain, not by `file_type`.** Sky labels
  Drive books `file_type: video`. The correct rule, learned the hard way on
  2026-12-04 (the first batch-1 fetch checked only `file.url` for Drive links
  and found 0 Drive files; it was fixed before anything was inserted):
  check `embed_code` src, `embed_url`, and `url` for all three kinds —
  `mediadelivery.net` → Bunny video, `youtube.com` / `youtu.be` → YouTube
  video, `drive.google.com` → Google Drive file.
- Video examples (verified playing, no login):
  - Course 230, first lecture: `https://player.mediadelivery.net/play/763352/c3a574c1-33f4-4e76-8483-d931a119d352`
  - Course 133 (باقة السوبر اساسيات التكاليف), lecture "المحاضره الاولى":
    `https://player.mediadelivery.net/play/765106/3c705ac4-8521-40fd-9e2a-18a84fe45de7`
    — tab title "المحاضره الاولى تكاليف", duration **1:43:38**, seek bar,
    play/pause, ±10s seek, mute, volume, settings, picture-in-picture,
    fullscreen; playback started and the time advanced. The player area was
    dark/blank for about 5 seconds before rendering.
  - 3 Bunny direct HLS streams (`*.b-cdn.net/*.m3u8`) and 2 YouTube lives
    (`youtu.be`, courses 182/183) were first misclassified as "other" with NULL
    video during the fetch; they were correctly mapped afterwards
    (`video_source='bunny'` / `'youtube'`).
- The 2 YouTube lectures are both live sessions using the same video
  `https://youtu.be/uY4eYlI9z8I`: sky-182 (باقة السوبر محاسبه شركات), lesson
  "لايف الميد", and sky-183 (باقة السوبر فاينال محاسبه شركات), lesson
  "لايف مراجعة الميد".

---

## 6. SheshKabab database schema

Read live on 2026-12-04 via the Retool "SheshKabab Supabase" resource
(SELECT only). The public schema has **26 tables**: `courses`,
`lesson_progress`, `bundle_courses`, `active_sessions`, `presence`,
`chapters`, `lessons`, `attachments`, `enrollments`, `activation_codes`,
`code_redemptions`, `bot_kv_store`, `colleges`, `users`, `tracks`, plus
`_bak_courses`, `_bak_chapters`, `_bak_lessons`, `_bak_lesson_progress`,
`_bak_attachments`, `_bak2_courses`, `_bak2_chapters`, `_bak2_lessons`,
`_bak2_enrollments`, `_bak2_activation_codes`, `_bak2_bundle_courses`
(the `_bak` / `_bak2` tables are backups).

### `courses` — 29 columns, in order

| # | Column | Type | Notes for the Sky sync |
|---|--------|------|------------------------|
| 1 | `id` | uuid | PK, generated by the DB |
| 2 | `slug` | text | `sky-{id}`, e.g. `sky-133`. Unique — no duplicate slugs exist in the DB |
| 3 | `title` | text | Sky course name, as listed |
| 4 | `subtitle` | text | v1 of the plan stored the coverage label here; v2 dropped it |
| 5 | `description` | text | Not filled from Sky (left alone) |
| 6 | `cover_image_url` | text | **Nothing to fill from** — the live Sky snapshot has no image/cover/trailer URL fields |
| 7 | `trailer_url` | text | Same as above |
| 8 | `instructor_name` | text | Sky teacher name |
| 9 | `instructor_avatar_url` | text | Not filled from Sky |
| 10 | `category` | text | Sky category, e.g. `الفرقه الرابعه قسم تسويق`, `الفرقه الاولي` |
| 11 | `level` | text | Not touched by the Sky plan |
| 12 | `is_free` | boolean | `true` for Sky rows |
| 13 | `price_cents` | integer | `0` on INSERT only; never updated on existing rows (no prices — see §7) |
| 14 | `currency` | text | Not touched |
| 15 | `published` | boolean | `true` for Sky rows |
| 16 | `featured` | boolean | Not touched |
| 17 | `rating` | real | Not touched |
| 18 | `learning_outcomes` | jsonb | Not touched |
| 19 | `requirements` | jsonb | Not touched |
| 20 | `kind` | text | `'sky'` |
| 21 | `faculty` | text | `'كلية التجارة'` |
| 22 | `year` | integer | 1–4, from the category (الفرقة) |
| 23 | `department` | text | Not touched |
| 24 | `term` | integer | **NULL** unless the course name explicitly says ترم أول / ترم تاني — Sky records no numeric term, so it is never guessed |
| 25 | `subject` | text | Sky subject, e.g. `محاسبة التكاليف` |
| 26 | `status` | text | `'published'` for live courses, `'archived'` for hidden ones |
| 27 | `sort_order` | integer | Not touched |
| 28 | `created_at` | timestamptz | DB default |
| 29 | `college_id` | uuid | Not touched |

Important: there is **no `source` column and no `sky_id` column** in the live
`courses` table, and **no `archived_at` column** either — even though the early
plan draft (`sheshkabab-sync-plan.md`) proposed tracking columns `sky_id`,
`source`, `coverage`, `last_seen_at`, `archived_at`. Those columns do not
exist, so the v2 plan only uses columns that exist. The Sky ID lives in the
slug (`sky-{id}`).

### `chapters` — 6 columns

`id` uuid, `course_id` uuid (FK → `courses.id`), `title` text,
`description` text (null), `order` integer, `created_at` timestamptz.

Pattern from existing data: one chapter per course, title mirrors the course
title, `order` 0. Example (EduLens course "صحه عامه",
slug `edulens-صحه-عامه-y2-2352`): one chapter, title "صحه عامه", `order` 0.

### `lessons` — 12 columns

`id` uuid, `chapter_id` uuid (FK → `chapters.id`), `title` text,
`description` text (null), `order` integer, `duration_seconds` integer,
`is_preview` boolean, `video_object_path` text (null),
`video_source` text, `video_url` text, `status` text, `created_at` timestamptz.

Existing EduLens lessons use `video_source: 'youtube'` with YouTube watch
URLs, `duration_seconds: 0`, `status: 'active'`. Sky lessons use
`video_source: 'bunny'` with the Bunny embed URL, `'youtube'` for the 2 real
YouTube lives, and NULL `video_url` / NULL `video_source` for document-only
lectures (e.g. ملزمه) that have a Drive attachment instead of a video.

### `attachments` — 9 columns

`id` uuid, `lesson_id` uuid (FK → `lessons.id`), `name` text, `kind` text,
`object_path` text, `source` text, `url` text, `size_bytes` integer,
`created_at` timestamptz.

Sky attachments are Drive files only: `kind: 'link'`, `object_path: ''`,
`source: 'external'`, `size_bytes: 0`, `url` = the Google Drive link
(e.g. `https://drive.google.com/file/d/1ptSpJ3xUuSCPrY5MfMBvaLmBYmlzIO9P/view?usp=drivesdk`).
Existing EduLens attachments follow the same pattern (names like "كتاب ج1",
"ملخص", "ملزمه مراجعه انتظام", URLs on `drive.google.com`).

### Row counts before the 2026-12-04 import

`courses`: 373 · `chapters`: 1,527 · `lessons`: 3,753 · `attachments`: 328.

Course status before: archived 343, active 19, published 11. Slugs:
`edulens-%`: 243 · `sky-%`: 48 (all 48 archived, e.g. `sky-100` مراجعة نظم
ومعلومات, `sky-101` مراجعة محاسبه ضريبيه, `sky-115` مراجعات مقدمة الاعمال,
`sky-117` منهج المحاسبه الماليه, `sky-118` مبادئ الاقتصاد) · 82 courses with
other slug prefixes. Note: `sky-100` and `sky-105` share the same title
"مراجعة نظم ومعلومات" but have distinct slugs — titles are not unique, slugs
are.

---

## 7. Sync rules

Agreed with the owner on 2026-12-04 and followed by every script and SQL file
in this repo:

1. **Key by the Sky numeric ID** (e.g. `/lessons/243`), never by name. The
   SheshKabab slug is `sky-{id}`. This is what prevents duplicates.
2. **Never DELETE.** Archiving means `status = 'archived'` (and `archived_at`
   in plan drafts — a column that does not exist in the live table, see §6).
   Old rows stay in the database and can be brought back.
3. **Archive Sky only, never EduLens.** The owner first proposed archiving
   literally everything to "add on clean"; he was advised against it because
   the 373 courses include 243 EduLens courses that are not Sky, and he agreed:
   hide ALL Sky courses only, then bring back only the new ones from this year.
4. **No prices.** Prices are not written on the SheshKabab side
   (`price_cents` is 0 in their data). Sky prices (150 / 200 / 250 / 350, …)
   are recorded in snapshots for diffing but are **not** stored in the DB.
   `price_cents = 0` is set on INSERT for new rows only; existing rows' prices
   are never updated.
5. **Year from the category (الفرقة):** الفرقة الأولى → 1, الثانية → 2,
   الثالثة → 3, الرابعة → 4. The category is the year; the subject is separate.
6. **Term is NULL** unless the course name explicitly says ترم أول / ترم تاني.
   Sky records no numeric term, so it is never guessed.
7. **One chapter per course**, title = course title, `order` 0. Lessons use
   `order` = lecture position, `duration_seconds` 0, `is_preview` false,
   `status` `'active'`.
8. **Idempotency:** every INSERT is guarded — `ON CONFLICT (slug) DO NOTHING`
   for courses, `NOT EXISTS` on the natural key for chapters (course + order 0),
   lessons (chapter + order), and attachments (lesson + url) — so a script or
   SQL file can be re-run without duplicating rows.
9. **No server dependency.** The scripts only fetch Sky and generate SQL. No
   EC2, no cron, no Retool Workflow, no Heroku scheduler.
10. **Review before running.** Every generated SQL file must be reviewed (dry
    run / `SELECT` first) before it is executed in Retool or the Supabase SQL
    Editor. The generic "archive everything not in the snapshot" statement is
    deliberately commented out in the publish plans, because the snapshot covers
    only the first teacher per subject — running it could wrongly archive a
    live second-teacher course.

## 8. What was actually done on 2026-12-04

Timeline (EET):

- **Morning:** Sky investigated from the public site (no login). 149 live
  courses found in the first crawl; course 24 confirmed 404; video embeds
  confirmed unprotected.
- **~20:43:** Owner asked what exactly to connect to add the videos of the two
  platforms (Ta3leem and Sky) into SheshKabab. Proposal: link both sources to
  the SheshKabab Supabase, recording each course with a source and source_id.
- **~21:04:** Retool resource "SheshKabab Supabase" created and tested by the
  owner. Read-only checks: 373 courses, 26 tables, schema as in §6.
- **~21:17–21:31:** Live run of `sky-direct-sync.js`: **156 live courses**.
  `sky-publish-plan.sql` (v1) and `sky-publish-plan-v2.sql` (current plan, no
  prices) generated from that snapshot.
- **~21:34–21:35:** Owner agreed: hide ALL Sky courses, then bring back only
  this year's new ones. He archived the Sky courses himself from the admin
  dashboard (archive action, source filter Sky) and confirmed "تم" (done).
- **~21:38–22:20:** The 156 courses were published via Retool. Gate check
  (read-only, run twice) `SELECT count(*) FROM courses WHERE slug LIKE
  'sky-%' AND status='published'` returned 0 both times before the insert.
  The live list was re-fetched from Sky inside Retool in 4 batches of 10
  subjects (34 / 42 / 42 / 38 = 156 lessons) and verified before inserting:
  156 lessons, 156 unique IDs, 0 duplicates, 0 missing title/instructor/
  subject/category/year. Inserted in one statement with a JSON parameter and
  `ON CONFLICT (slug) DO NOTHING`.
- **~22:42–22:45:** Schema inspection of `chapters` / `lessons` /
  `attachments` (read-only) to prepare the lessons import. The owner then
  noticed the published courses were empty inside (0 lessons) — only the
  `courses` rows had been added.
- **~22:56–23:05:** Lessons fetch plan built (`sky-lessons-plan.sql`, 7,474
  lines): 156 chapter INSERTs, 985 lesson INSERTs, 312 attachment INSERTs,
  from a live fetch of all 156 courses (985 lectures, 1,112 files: 798 Bunny
  video, 2 YouTube video, 312 Drive files, 0 unclassified; 796 Bunny-video
  lectures, 2 YouTube-video, 182 Drive-only, 5 with no file at all). A Bunny
  video was tested in the browser and played (1:43:38, no login).
- **~23:06–23:41:** Lessons added via Retool in 8 batches of 20/16 courses,
  fetched live as Inertia JSON, inserted with `NOT EXISTS` guards.

### Final verified results (2026-12-04, 21:40 UTC)

- Courses: **529 total** (373 + 156). `edulens-%`: 243 (unchanged).
  `sky-%`: **204 total** = 48 archived (the pre-existing archived Sky rows,
  unchanged) + **156 published** (the new rows).
- Overall status after: archived 346, active 19, published 164.
- Chapters added: **156** (one per published Sky course).
- Lessons added: **990** — 797 Bunny, 2 YouTube, 191 with no video
  (document-only lectures with a Drive attachment instead).
- Attachments added: **310** (Google Drive files only).
- Nothing was deleted, no prices were changed, no EduLens course was touched.

### Two number discrepancies, explained honestly

1. **985 vs 990 lessons.** The SQL plan (`sky-lessons-plan.sql`) counted 985
   lectures from the Python fetch; the live Retool insert re-fetched Sky and
   inserted **990**. The DB-verified count is 990; the 5-lecture difference
   comes from the re-fetch and from the Drive-classifier fix (see §5). The
   same applies to Bunny 798 → 797 and Drive files 312 → 310.
2. **149 vs 156 courses.** The morning crawl found 149; the evening full run
   found 156 — likely new listings or redirect variation between runs. The
   DB-verified count is 156.
3. **3 non-Sky courses shifted published → archived** between the earlier
   measurement (archived 343, published 11) and the final one (archived 346,
   published 164 = 156 new + 8 non-Sky). That shift is **not** from the insert
   — an `INSERT … ON CONFLICT DO NOTHING` cannot change existing rows — it
   reflects a change to 3 non-Sky courses made outside this task between the
   two measurements. It was not explained further.

### The 10 courses with 0 lectures

Each got its chapter but no lessons or attachments — they are empty on Sky
itself (verified live, re-fetched 231 and 290):

| Sky ID | Course (as listed on Sky) |
|--------|---------------------------|
| 231 | باقة الميد تيرم بحوث تسويق |
| 270 | ادارة الانتاج انتظام فاينال |
| 271 | ادارة توريدا انتظام فاينال |
| 284 | مراجعة اصول محاسبه 1 |
| 285 | مراجعة مبادئ اقتصاد |
| 286 | مراجعة رياضيات الاعمال |
| 287 | مراجعة مبادئ القانون |
| 288 | مراجعة اصول الاداره |
| 289 | مراجعة دراسه بلغه |
| 290 | مراجعة علم سياسه |

### Spot-check (course sky-230, باقة ميد تيرم اتصالات تسويقيه)

4 lessons, orders 0–3: المحاضره الاولى (bunny,
`player.mediadelivery.net/play/763352/c3a574c1-33f4-4e76-8483-d931a119d352`),
ملزمه (no video), المحاضره الثانيه (bunny), مراجعه شامله (bunny).
1 attachment: name ملزمه, Drive URL exactly as on Sky.

### Sample published rows

- `sky-133` "باقة السوبر اساسيات التكاليف" — احمد فهمي, محاسبة التكاليف,
  الفرقه الثانيه, year 2, كلية التجارة, kind `sky`, published, `is_free`
  true, `price_cents` 0.
- `sky-135` "باقة السوبر رياضة التمويل والاستثمار" — شمس الروبي, رياضة
  الاستثمار, الفرقه الثانيه, year 2, same flags.

## 9. How to detect new courses and new videos

The owner asked exactly this on 2026-12-04: "when something new comes down,
a new video or a new course, how do I know, and how do I add it?"

1. **Re-fetch the live Sky list** — `node sky-direct-sync.js live --existing
   existing.json --out sync.sql` (see §14), or re-run `sky-lessons-fetch.py`.
   It fetches the current Inertia version, then `/lessons?page=1`, then every
   subject's first teacher, and collects lessons keyed by Sky numeric ID.
2. **Compare with what is already in the database:**
   `SELECT slug FROM courses WHERE slug LIKE 'sky-%'` in Retool, and compare
   with the live IDs.
   - A **new ID on Sky that is not in the DB** = a new course.
   - A **new lecture inside an existing course** (lecture count for that
     course grew, or a new lecture position/name appeared) = a new video.
   - An **ID that disappeared from Sky** = a candidate to archive — but
     verify it live first (open `/lessons/{id}`: a 404 confirms it). Never
     archive from an old file alone: on 2026-12-04 Sky had 149–156 live
     courses vs 109 in the owner's old file, so archiving from the old file
     would have wrongly hidden current courses.
   - A **price or coverage change** on an existing course is recorded in the
     diff (`sky-sync.js` flags price and coverage changes) but is **not**
     written to the DB, because no prices are stored.
3. **Keep dated snapshots.** `sky-sync.js` saves a snapshot per date and diffs
   two snapshots into added / archived / changed. Tested on sample data: it
   correctly archived course 24 (404 live), flagged new course 243
   (سوبر فاينال, 350), and caught a price change on course 101 (150 → 200).
   It has **not** run on the owner's real 109-course file — that file was
   never uploaded.
4. **Frequency:** there is no automatic check. The owner asked for prompt
   additions, so the practical rhythm is: re-run the live fetch whenever Sky
   is expected to have released something (new term, midterm/final season),
   and compare. The Telegram `sky-bot` is supposed to alert on new items, but
   whether it is currently running is unknown (see §2).

## 10. How to add them

1. Run the fetch script for the new/changed courses only, or for all courses
   (the full fetch takes ~6 minutes for 156 courses).
2. Regenerate the SQL — `sky-lessons-regen.py` regenerates the SQL from the
   saved JSON without re-fetching.
3. **Review the SQL first.** Check the counts (new courses, new lessons, new
   attachments), check that no `DELETE` appears anywhere, and check that no
   `edulens-%` slug is touched.
4. Run it in Retool: open the Untitled draft app in https://zoll2.retool.com,
   use query1 against the **"SheshKabab Supabase"** resource, paste the SQL,
   run it in batches if it is large. (On 2026-12-04 the lessons were inserted
   in 8 batches of 20/16 courses.) Alternatively use the Supabase SQL Editor.
5. Verify with the checklist in §11.
6. If the new course is a **new video inside an existing course**, the chapter
   already exists — only a new lesson row (and its Drive attachment, if any)
   is inserted, with `order` = the lecture's position, `video_source` =
   `'bunny'` (or `'youtube'`), `video_url` = the embed URL from the file's
   `embed_code`.

## 11. Verification checklist

After any publish or lessons import, run these read-only checks in Retool:

```sql
-- published Sky courses
SELECT count(*) FROM courses WHERE slug LIKE 'sky-%' AND status='published';
-- expected: 156 (on 2026-12-04)

-- Sky breakdown
SELECT status, count(*) FROM courses WHERE slug LIKE 'sky-%' GROUP BY status;
-- expected: archived 48, published 156

-- EduLens untouched
SELECT count(*) FROM courses WHERE slug LIKE 'edulens-%';
-- expected: 243

-- total courses
SELECT count(*) FROM courses;
-- expected: 529

-- chapters / lessons / attachments for the published Sky courses
SELECT count(*) FROM chapters  c JOIN courses co ON c.course_id = co.id
 WHERE co.slug LIKE 'sky-%' AND co.status='published';   -- expected: 156
SELECT count(*) FROM lessons   l JOIN chapters c ON l.chapter_id = c.id
 JOIN courses co ON c.course_id = co.id
 WHERE co.slug LIKE 'sky-%' AND co.status='published';   -- expected: 990
SELECT count(*) FROM attachments a JOIN lessons l ON a.lesson_id = l.id
 JOIN chapters c ON l.chapter_id = c.id
 JOIN courses co ON c.course_id = co.id
 WHERE co.slug LIKE 'sky-%' AND co.status='published';   -- expected: 310

-- video sources
SELECT video_source, count(*) FROM lessons l
 JOIN chapters c ON l.chapter_id = c.id
 JOIN courses co ON c.course_id = co.id
 WHERE co.slug LIKE 'sky-%' GROUP BY video_source;
-- expected: bunny 797, youtube 2, null 191
```

Then spot-check in the admin panel (https://admin.sheshkabab.tech, Courses,
source filter Sky): open a course, confirm the lesson count is > 0, open a
lecture, and confirm the video plays.

## 12. Known limitations and open questions

- **Bunny support in the SheshKabab frontend is unconfirmed.** Existing
  lessons use `video_source='youtube'`; Sky lessons use `'bunny'`. The Bunny
  embed URL itself plays fine standalone (verified 2026-12-04, 1:43:38, no
  login), but if the site's video player only recognises `'youtube'`, the
  Bunny lessons will not play inside SheshKabab until the player is taught
  `'bunny'` (embed iframe `player.mediadelivery.net`). This is the one open
  question before relying on the lessons import. Check the player code in
  the private `ispottu-tech/SheshaKabab` repo, or check the DB:
  `SELECT video_source, count(*) FROM lessons GROUP BY video_source;` — if no
  Bunny URL already exists in `video_url`, the frontend has probably never
  had to play one.
- **First teacher per subject only.** See §4 point 5.
- **No dates on Sky.** "New this year" cannot be proven from Sky alone; a
  course can be old and still listed. The sync trusts "currently listed on
  Sky" as the definition of current.
- **No cover/trailer images.** Sky's snapshot has no image fields, so
  `cover_image_url` / `trailer_url` are left empty for Sky courses.
- **No `source` / `sky_id` / `coverage` / `last_seen_at` / `archived_at`
  columns** in the live `courses` table. The Sky ID is only recoverable from
  the slug. If proper tracking columns are wanted later, they must be added
  to the table first (migration in `lib/db/migrations/`).
- **Lecture counts can differ between fetches** (985 vs 990 on the same day).
  Always re-fetch live and use the DB-verified count, not a saved plan file.
- **130 lectures have multiple files;** only the first video file per lecture
  is inserted as the lesson video, and only Drive files become attachments.
  The 2 extra video files beyond the first per lecture are noted in SQL
  comments in `sky-lessons-plan.sql`, not inserted.
- **The `sky-bot` Telegram monitor** may or may not be running (unknown).
- **The 10 zero-lecture courses** (§8) are empty on Sky itself; there is
  nothing to import for them until Sky adds lectures.

## 13. Next: Ta3leem

After Sky, the owner said: "so we finish Sky, then move to the next one."
The other source is **Ta3leem Online** (https://ta3leem-online.com/api) — its
videos also need to go into SheshKabab. The exact scope has not been defined
yet. Known facts: the Ta3leem dashboard was fixed on 2026-12-03 (upstream
returns 6,038 students, 188 courses, 5,081 lectures; videos are inside each
course → chapter → lecture via the `youtube` field); upstream requires a
bearer token + API key obtained from the Ta3leem servers, entered by the
owner, never in chat and never in this repo. The Ta3leem project lives in the
private repo https://github.com/nealonmask-stack/t3leem with Render services
`ta3leem-dashboard-api` and `ta3leem-dashboard-web`.

## 14. Files in this repo

| File | What it is |
|------|-----------|
| `README.md` | This file — everything, in English. |
| `sky-direct-sync.js` | **Main script.** Node 20, no libraries. Fetches the live Sky list (Inertia, first teacher per subject), normalises Arabic names, classifies coverage (سوبر فاينال / مراجعات / بعد الميدتيرم / ميدتيرم / فاينال / سوبر / منهج كامل), takes year from the category, leaves `term` NULL unless the name says ترم أول/تاني, and outputs SQL only: INSERT new (slug `sky-{id}`, `price_cents` 0, coverage in subtitle in v1), UPDATE for price/coverage/name changes, UPDATE `status='archived'` for missing — never DELETE. Usage: `node sky-direct-sync.js live --existing existing.json --out sync.sql`, `node sky-direct-sync.js diff --old … --new … --out sync.sql`, `node sky-direct-sync.js test`. Its header comment also describes a Retool Workflow version (not used — the owner rejected server-dependent sync). |
| `sky-sync.js` | Earlier snapshot/diff script. Node 20, no libraries. Keys courses by Sky numeric ID, normalises names, classifies coverage, saves dated snapshots, diffs them into added / archived / changed (price, coverage, lecture count). Usage: `node sky-sync.js snapshot --in courses.json --out snapshot-2026-12-04.json`, then `node sky-sync.js diff --old snapshot-2026-12-04.json --new snapshot-2026-12-05.json`. Tested on sample data only; never ran on the owner's real 109-course file. |
| `sky-lessons-fetch.py` | Fetches lectures/files for all 156 live courses from `/lessons/{id}` (Inertia JSON), classifies files by embed domain (Bunny / YouTube / Drive), writes `sky-lessons-live-2026-12-04.json`. Re-fetching all 156 takes ~6 minutes. |
| `sky-lessons-regen.py` | Regenerates `sky-lessons-plan.sql` from the saved `sky-lessons-live-2026-12-04.json` without re-fetching Sky. |
| `sky-lessons-plan.sql` | Generated plan (7,474 lines): 156 chapter INSERTs, 985 lesson INSERTs, 312 attachment INSERTs, all guarded with `NOT EXISTS`, no DELETE. **Superseded by the live Retool insert (990 lessons, 310 attachments)** — keep for reference, re-fetch before running. |
| `sky-publish-plan-v2.sql` | **Current course publish plan.** 156 INSERTs, no prices: touches only `slug`, `title`, `instructor_name`, `subject`, `category`, `year`, `faculty='كلية التجارة'`, `kind='sky'`, `status='published'`, `published=true`, `is_free=true`, `price_cents=0` (INSERT default only). Re-publish 0 by known ID + one generic re-publish statement; archive 20 no-ops (the known `sky-100..120` IDs, already archived). No DELETE anywhere. |
| `sky-publish-plan.sql` | v1 of the publish plan (226 lines; stored coverage in `subtitle` and included prices — superseded by v2). |
| `sheshkabab-sync-plan.md` | The original sync plan written 2026-12-04 ~17:40 EET, **in Arabic**. "Do NOT archive everything yet; archiving is only `status='archived'`, never DELETE, and only after a live Sky snapshot and diff." Contains the SQL template with the proposed (non-existent) tracking columns and the Retool notes. Kept as the original record; the English README above is the current version. |
| `sky-live-2026-12-04.json` | Live snapshot: the 156 courses (IDs 133–290) from the 2026-12-04 run. |
| `sky-lessons-live-2026-12-04.json` | Fetched lectures/files per course for all 156 courses (2026-12-04). |
| `sheshkabab-sky-existing-known.json` | The 20 known Sky slugs in the DB before the publish (`sky-100` to `sky-120`, skipping `sky-116`), all archived. Only 20 of the 48 `sky-%` slugs were known by ID at that point; the full list needs `SELECT slug FROM courses WHERE slug LIKE 'sky-%'` in Retool. |

## 15. Security

- **No secrets in this repo.** Verified by scanning every file for passwords,
  tokens, API keys, bearer tokens, JWTs, and database connection strings
  before publishing: none found. The scripts contain no credentials and make
  no authenticated requests — Sky is read without any login.
- The SheshKabab Supabase password was entered by the owner directly in
  Retool and lives only there. The Retool resource connection details (host,
  port, database, username) are listed in §2 because they are connection
  identifiers, not credentials, and are needed to reproduce the setup — but
  the password is not here and must never be added.
- Never paste a bearer token, API key, password, or any login into chat, into
  a file in this repo, or into a commit. Secrets are entered by the owner
  himself in Render / Retool / the admin panel / on the platform.
- Two Ta3leem bearer tokens were sent in chat by the owner himself on
  2026-12-03 (he insisted, and said he would rotate them after they worked).
  They were used transiently for testing only, were never saved in any file,
  and must never be repeated or committed. They still need rotation by the
  owner. An `APP_PASSWORD` was also exposed in a screenshot and in chat that
  day and should be rotated.

## 16. Reproducibility notes

- Node 20+ (built-in `fetch`, no libraries) for `sky-direct-sync.js` and
  `sky-sync.js`; Python 3 (standard library only) for the fetch/regen scripts.
- No EC2, no server, no cron, no paid service is needed to reproduce any of
  this. The only service that needs an account is Retool, to run the SQL
  against Supabase — and the Supabase SQL Editor works as an alternative.
- Sky's Inertia version changes over time: always fetch it fresh from the
  `/lessons` HTML; the scripts do this and retry once on HTTP 409.
- All counts in §8 were verified live on 2026-12-04 by read-only SQL in
  Retool and by re-fetching Sky. If you re-run the scripts on a later date,
  expect the numbers to have moved — that is the point of the sync.
