-- sky-lessons-plan.sql — Sky lessons/chapters/attachments import for SheshKabab
-- Generated 2026-12-04 from live Sky data. READ-ONLY plan: DO NOT run blindly.
-- Source: https://sky.jesoorlms.com/lessons/{id} (Inertia JSON, no login needed).
--
-- MAPPING (SheshKabab schema, from Retool read-only inspection):
--   courses:  one row per Sky course already inserted as slug='sky-{id}' (156 rows).
--   chapters: ONE chapter per course, title = course title, "order" = 0,
--             course_id looked up by slug: (SELECT id FROM courses WHERE slug='sky-{id}').
--   lessons:  ONE lesson per Sky lecture, title = lecture name, "order" = lecture position,
--             chapter_id looked up by course slug + chapter "order"=0,
--             duration_seconds=0, is_preview=false, video_object_path=NULL, status='active'.
--   attachments: ONLY for non-video files (Google Drive books/summaries).
--             kind='link', object_path='', source='external', size_bytes=0,
--             url = the Drive link from the file's embed_code, lesson looked up by
--             course slug + chapter order 0 + lesson "order" (lecture position).
--
-- VIDEO DECISION — CONFIRM WITH THE USER BEFORE RUNNING:
--   Existing SheshKabab lessons use video_source='youtube' with YouTube watch URLs.
--   Sky videos are mostly BunnyCDN embeds (player.mediadelivery.net/play/...).
--   This plan uses video_source='bunny' and video_url=<Bunny embed URL> for them,
--   because 'youtube' would be wrong for a Bunny player. If the frontend only
--   recognises 'youtube', it must be taught 'bunny' (or the embed URL stored
--   elsewhere) before these lessons will play.
--   Two exceptions found live: a few lectures are YouTube lives (youtu.be) —
--   those use video_source='youtube' with the youtu.be URL; and a few are
--   Bunny direct HLS streams (*.b-cdn.net/*.m3u8) — those use video_source='bunny'.
--   Lectures whose only file is a Drive book get a lesson with video_source=NULL,
--   video_url=NULL plus an attachment row for the Drive file. Extra video files
--   beyond the first per lecture are NOT inserted (attachments are Drive-only by
--   design) and are listed in comments below where they occur.
--   10 live courses (231, 270, 271, 284-290) return 0 lectures on Sky itself
--   (verified live 2026-12-04) — they get a chapter but no lessons.
--
-- IDEMPOTENCY: every statement is guarded with NOT EXISTS on the natural key
--   (chapter: course_id + order 0; lesson: chapter_id + order; attachment:
--   lesson_id + name), so re-running the file inserts nothing twice.
--   No DELETE anywhere in this file. No prices are touched.
--   Chapter/lesson/attachment ids are gen_random_uuid() (pgcrypto).
--   Run in a transaction and check row counts after each section.

-- TOTALS (live, 2026-12-04): courses=156 lectures=985 files=1112 bunny_video=798 youtube_video=2 drive_files=312 other=0 lectures_no_files=5 lectures_multi_files=130 failed=[]

-- ===== sky-133: باقة السوبر اساسيات التكاليف (13 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر اساسيات التكاليف', NULL, 0, now()
FROM courses c WHERE c.slug='sky-133'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تبويب التكاليف', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3c705ac4-8521-40fd-9e2a-18a84fe45de7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1uJ0AC40FtHrK6URPa36RKnpnPkNEmge8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/4730aacf-aae3-4871-aef9-ee2dc7b01ceb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0ed16b34-23f8-439d-9f83-26c9868b929a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/7a08c93e-5fa2-41a3-b1b8-2919dc5d883e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/de5eee25-47b3-40b2-a31f-4d43361bf17d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'النظري', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f7a875c2-6d95-47fe-b618-5551c6d4441e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/dbb96681-b0df-4fd0-842f-c2c53a1202de', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج 2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8fba68ab-4038-4b4e-8024-48a4f63f4ab7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/65e73181-2295-4aaf-87dc-d939e0923122', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1O7cknJH0uE7_4ggw6QyyrA4nRjlw_j-H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'صرف المواد', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8710cf45-f8f0-42aa-be28-37f185eccc12', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0645e20-1878-410d-a5bf-08132cb3c1a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-133' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);

-- ===== sky-134: باقة. السوبر فاينال محاسبه التكاليف (13 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة. السوبر فاينال محاسبه التكاليف', NULL, 0, now()
FROM courses c WHERE c.slug='sky-134'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تبويب التكاليف', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3c705ac4-8521-40fd-9e2a-18a84fe45de7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1uJ0AC40FtHrK6URPa36RKnpnPkNEmge8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/4730aacf-aae3-4871-aef9-ee2dc7b01ceb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0ed16b34-23f8-439d-9f83-26c9868b929a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/7a08c93e-5fa2-41a3-b1b8-2919dc5d883e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/de5eee25-47b3-40b2-a31f-4d43361bf17d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'النظري', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f7a875c2-6d95-47fe-b618-5551c6d4441e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/dbb96681-b0df-4fd0-842f-c2c53a1202de', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج 2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8fba68ab-4038-4b4e-8024-48a4f63f4ab7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/65e73181-2295-4aaf-87dc-d939e0923122', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1O7cknJH0uE7_4ggw6QyyrA4nRjlw_j-H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'صرف المواد', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8710cf45-f8f0-42aa-be28-37f185eccc12', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0645e20-1878-410d-a5bf-08132cb3c1a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-134' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);

-- ===== sky-135: باقة السوبر رياضة التمويل والاستثمار (17 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر رياضة التمويل والاستثمار', NULL, 0, now()
FROM courses c WHERE c.slug='sky-135'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( الفائده والجمله)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f7a09ae-8e23-4bf8-a642-ad04d35f8aaf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1th-ePith5CFcm_6xcPCENKkyMrRs25wb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول الفائده والجمله', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/43fc020b-c4cd-4d08-adbb-78d26350292b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني القيمه الحاليه والخصم', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/da8cc21f-30f4-42fd-b1e3-02e4432c6020', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث تسوية الديون', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/13f81409-bdba-47a7-8d6e-c9a2037e5a95', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c5a0e7f9-b384-4407-b094-6100b24ffe18', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس سداد القروض', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/bb411e0c-9177-4017-8e95-0bb66b6c1a47', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/159c476f-c7cd-4891-8e5f-2f30af1ff6e0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/051b7637-8b8e-495d-9e63-4b772f99d9e4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المراجعه', 'link', '', 'external', 'https://drive.google.com/file/d/1T8zBnWk_GW9qCMNNIfMOBsGQYMWj6ZYp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المراجعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة مراجعه طلاب الدمج', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1T8zBnWk_GW9qCMNNIfMOBsGQYMWj6ZYp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a45a4c5e-9290-4acc-a64f-5a5d0865d9f7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b60578c6-1b84-4dd6-8923-a80bae66be0b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'القيمه الحاليه والخصم ( الفائده المركبه )', NULL, 13, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/366064c7-01ed-4b88-bad6-37a62ddb412e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 13);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 14, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 14);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1koUQ3BcOQf5kv2T4o-iqKn-mr45UKR6k/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0 AND l."order" = 14
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس القروض ج2 ( الفائده البسيطه )', NULL, 15, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/76657532-f72b-4290-9a0b-237b25b0ff36', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 15);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه ( تسوية الديون)', NULL, 16, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/62993afa-2002-4d84-a4b9-4c52a650a205', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-135' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 16);

-- ===== sky-136: باقة السوبر فاينال رياضة التمويل والاستثمار (17 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال رياضة التمويل والاستثمار', NULL, 0, now()
FROM courses c WHERE c.slug='sky-136'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( الفائده والجمله )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f7a09ae-8e23-4bf8-a642-ad04d35f8aaf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1th-ePith5CFcm_6xcPCENKkyMrRs25wb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول الفائده والجمله', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/43fc020b-c4cd-4d08-adbb-78d26350292b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني القيمه الحاليه والخصم', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/da8cc21f-30f4-42fd-b1e3-02e4432c6020', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالثه تسوية الديون', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/13f81409-bdba-47a7-8d6e-c9a2037e5a95', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع الدفعات', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c5a0e7f9-b384-4407-b094-6100b24ffe18', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس سداد القروض', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/bb411e0c-9177-4017-8e95-0bb66b6c1a47', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/159c476f-c7cd-4891-8e5f-2f30af1ff6e0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/051b7637-8b8e-495d-9e63-4b772f99d9e4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المراجعه', 'link', '', 'external', 'https://drive.google.com/file/d/1T8zBnWk_GW9qCMNNIfMOBsGQYMWj6ZYp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المراجعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة مراجعة طلاب الدمج', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة مراجعة طلاب الدمج', 'link', '', 'external', 'https://drive.google.com/file/d/1T8zBnWk_GW9qCMNNIfMOBsGQYMWj6ZYp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة مراجعة طلاب الدمج');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a45a4c5e-9290-4acc-a64f-5a5d0865d9f7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده 1', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b60578c6-1b84-4dd6-8923-a80bae66be0b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'القيمه الحاليه والخصم ( الفائده المركبه )', NULL, 13, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/366064c7-01ed-4b88-bad6-37a62ddb412e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 13);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 14, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 14);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1koUQ3BcOQf5kv2T4o-iqKn-mr45UKR6k/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0 AND l."order" = 14
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس القروض ج2 ( الفائده البسيطه )', NULL, 15, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/76657532-f72b-4290-9a0b-237b25b0ff36', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 15);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه ( تسوية الديون)', NULL, 16, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/62993afa-2002-4d84-a4b9-4c52a650a205', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-136' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 16);

-- ===== sky-137: باقة السوبر تكنولوجيا المعلومات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر تكنولوجيا المعلومات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-137'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول مفاهيم تكنولوجيا', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/0484b58e-4268-46de-9514-938eb6f8bbf9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f05fa299-b68b-4f97-bebe-18f3c25cb4d8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1QNCr5lUJBGLiC0uVGxGTc8CeQXSWALMc/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://vz-190e0eb4-2ce.b-cdn.net/24285e20-e6ac-46aa-ab52-4b4dd259a089/playlist.m3u8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3efd92a3-ef26-4a39-808d-844bccbc54d0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1Rdq9_yTpD0Q74EjsHBLumhJ4ToiI6vmM/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/13S8E627kD5EOmLXw63WMwP4f_vF-f0Oe/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/33513959-10bd-432a-9bca-5a6b41adf193', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-137' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-138: باقة السوبر فاينال تكنولوجيا المعلومات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال تكنولوجيا المعلومات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-138'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول المفاهيم الأساسية للتكنولوجيا', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/0484b58e-4268-46de-9514-938eb6f8bbf9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f05fa299-b68b-4f97-bebe-18f3c25cb4d8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب تكنولوجيا', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1QNCr5lUJBGLiC0uVGxGTc8CeQXSWALMc/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/24285e20-e6ac-46aa-ab52-4b4dd259a089', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3efd92a3-ef26-4a39-808d-844bccbc54d0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1Rdq9_yTpD0Q74EjsHBLumhJ4ToiI6vmM/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/13S8E627kD5EOmLXw63WMwP4f_vF-f0Oe/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/33513959-10bd-432a-9bca-5a6b41adf193', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-138' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-139: باقة السوبر اصول التسويق (13 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر اصول التسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-139'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( اساسيات التسويق )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fd5726ef-df85-4bfc-9e83-a36e749a2ce2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه المحاضره الاولى', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/105r_SRhT61G7rwxQFpQ4wizL7Vgl-iG1/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcb13418-a6c9-4a32-b5b8-daccbbd45c9d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1b2CY1PY29EQBkYoMZHu68oPi32RYPi2N/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/deaa3e61-df50-4a0e-b4ab-1983879c6034', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/008d2e4e-1889-4089-8e8a-1e0226b89732', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/325b6c42-30a0-48cf-9310-e8a12d7a33c1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/77330010-61bd-47ea-b207-2522ed923993', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الرابع', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00c1844d-56b8-4165-a30e-c555c67b29f5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1SInITTfMTwFnwUlnjnIqYINu-YknpZMY/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00a0b137-bf66-41b6-9707-10ee0ff128c7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/62534000-7fa0-4dca-b706-e45927f1388e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcc1b692-7347-4a67-9048-129bd8891c49', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-139' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);

-- ===== sky-140: باقة السوبر فاينال اصول التسويق (13 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال اصول التسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-140'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( اساسيات التسويق )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fd5726ef-df85-4bfc-9e83-a36e749a2ce2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المحاضره الاولى', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/105r_SRhT61G7rwxQFpQ4wizL7Vgl-iG1/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcb13418-a6c9-4a32-b5b8-daccbbd45c9d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1b2CY1PY29EQBkYoMZHu68oPi32RYPi2N/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/deaa3e61-df50-4a0e-b4ab-1983879c6034', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/008d2e4e-1889-4089-8e8a-1e0226b89732', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعة', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/325b6c42-30a0-48cf-9310-e8a12d7a33c1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/77330010-61bd-47ea-b207-2522ed923993', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الرابع', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00c1844d-56b8-4165-a30e-c555c67b29f5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1SInITTfMTwFnwUlnjnIqYINu-YknpZMY/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00a0b137-bf66-41b6-9707-10ee0ff128c7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/62534000-7fa0-4dca-b706-e45927f1388e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcc1b692-7347-4a67-9048-129bd8891c49', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-140' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);

-- ===== sky-141: باقة السوبر صحه عامه (14 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر صحه عامه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-141'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/29b019fa-1c54-4331-8daf-ceec51bf3774', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1hrY0RVVDPl-KfnLVLLG_s-GgxUDy2LNU/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27c46354-a108-4ec0-8983-4dac31ae739f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/e5460f69-2e4d-4a8e-9253-9de3fd86095b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/78cb3e1a-f18c-410b-b106-e7451e8bbd37', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/f6b83676-9d49-49a9-b546-671f6b54921a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bd5d738c-38b9-4a52-a000-3ecfee23c30d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه صحه عامه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/66cbb2c0-2e16-4c01-aeda-a9e05e0c9fef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/22cdd3a5-d4ee-4594-9257-41376e58130d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1iZvqJotQuEBW5sAHRy0HPoteUEBv1h3f/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1ln-xcwqa1Wj7yQox7PYOG2VO_954mEyf/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/393fd047-d162-4d86-9fc9-ebd895ea6577', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل 8و11', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5da7bd46-5610-4e4e-9098-33ebb00e52e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل 12', NULL, 13, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27782155-0e7a-4a9e-825f-4556f97c18ad', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-141' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 13);

-- ===== sky-142: باقة السوبر فاينال صحه عامه (14 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال صحه عامه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-142'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/29b019fa-1c54-4331-8daf-ceec51bf3774', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1hrY0RVVDPl-KfnLVLLG_s-GgxUDy2LNU/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
-- NOTE sky-142 lecture pos 2: extra video file skipped (attachments are Drive-only): المحاضره الثانيه (file id 1513, bunny)
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27c46354-a108-4ec0-8983-4dac31ae739f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/e5460f69-2e4d-4a8e-9253-9de3fd86095b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/78cb3e1a-f18c-410b-b106-e7451e8bbd37', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/f6b83676-9d49-49a9-b546-671f6b54921a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bd5d738c-38b9-4a52-a000-3ecfee23c30d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/22cdd3a5-d4ee-4594-9257-41376e58130d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/66cbb2c0-2e16-4c01-aeda-a9e05e0c9fef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1iZvqJotQuEBW5sAHRy0HPoteUEBv1h3f/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1ln-xcwqa1Wj7yQox7PYOG2VO_954mEyf/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع والعاشر', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/393fd047-d162-4d86-9fc9-ebd895ea6577', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل 8و11', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5da7bd46-5610-4e4e-9098-33ebb00e52e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل 12', NULL, 13, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27782155-0e7a-4a9e-825f-4556f97c18ad', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-142' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 13);

-- ===== sky-143: باقة السوبر محاسبه ماليه (13 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر محاسبه ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-143'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( تعريف المحاسبه - المعادله المحاسبيه )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/00f93043-e99f-45ac-8d5d-5abf0f08d9b5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1Oip2vD2c_osHNhA8tszDUqN3S-byFaQE/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'العمليات المالية', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/edd0eab1-3528-47ac-9631-eda942925375', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'قيود اليوميه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/36c4dbd3-32a8-466f-b8da-94978bbcf228', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'دفتر الاستاذ وميزان المراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/967233d6-b91d-4a77-b93a-c47121768409', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث ( عمليات راس المال )', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/096ef1a3-0b31-404f-bc2d-a6aa622381dd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/dad64fe8-f3c1-49d5-b7e7-7336927bce04', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/47e9eafe-271e-4980-950a-1fe034075db5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/76c85056-d468-48b3-8f66-798e9399d52a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/14qT257_ex2bMcPZW1erVrYoH7chevvoC/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج2', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0934dd4-421c-4229-8038-3dd784b82f07', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج3', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f0f3761-03d5-48ad-bfb2-1a172af31caf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج1', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/ce64973e-b6ba-40cf-a3f2-cf111c119b38', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-143' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);

-- ===== sky-144: باقة السوبر فاينال محاسبه ماليه (13 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال محاسبه ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-144'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( تعريف المحاسبه - معادلة المركز المالي )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/00f93043-e99f-45ac-8d5d-5abf0f08d9b5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج 1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1CO1XP-0jZRPZcH985RT2EdZAgmt_CfD3/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'العمليات المالية', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/edd0eab1-3528-47ac-9631-eda942925375', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'قيود يوميه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/36c4dbd3-32a8-466f-b8da-94978bbcf228', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'دفتر الاستاذ وميزان المراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/967233d6-b91d-4a77-b93a-c47121768409', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث ( عمليات راس المال)', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/096ef1a3-0b31-404f-bc2d-a6aa622381dd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس البضاعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/dad64fe8-f3c1-49d5-b7e7-7336927bce04', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/47e9eafe-271e-4980-950a-1fe034075db5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/76c85056-d468-48b3-8f66-798e9399d52a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/14qT257_ex2bMcPZW1erVrYoH7chevvoC/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج2', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0934dd4-421c-4229-8038-3dd784b82f07', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج3', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f0f3761-03d5-48ad-bfb2-1a172af31caf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج1', NULL, 12, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/ce64973e-b6ba-40cf-a3f2-cf111c119b38', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-144' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 12);

-- ===== sky-145: باقة السوبر مبادئ الاقتصاد (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر مبادئ الاقتصاد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-145'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( مفاهيم وادوات التحليل الاقتصادي )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/30cb6a71-0b65-406b-baaa-6bba8784761c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج 1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1scWWVXX7mRK-P9FfTqUUTTAVxmrRlAVJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مفاهيم وادوات التحليل الاقتصادي', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/7380d2a8-4ec0-46fb-b3dc-8f57e1483d53', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/6b4309e7-c048-4093-8a55-ea25e73ef7e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/8b7f8d1c-35e0-4ecb-a888-c33bc91b7cab', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعات شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bbd6ad18-fa33-49a3-985a-ded7f1589c19', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'بنك الاسئله المتوقعه', NULL, 6, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'بنك الاسئله المتوقعه', 'link', '', 'external', 'https://drive.google.com/file/d/1ol4FSXj57BeHEhS5BWaLZAzznKQ_4IX8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'بنك الاسئله المتوقعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1UTrFmW0DFn_JFXVoo83VbFf_18SuSDnn/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/6a84c84b-24dc-4c2b-b816-01119cab98fd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a181f32c-ee8e-406a-ac46-6e53b52cefda', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/925606bc-3361-4b37-bc8b-f24f4c10aa0c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-145' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-146: باقة السوبر فاينال مبادئ الاقتصاد (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال مبادئ الاقتصاد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-146'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( مفاهيم وادوات العلم الاقتصادي )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/30cb6a71-0b65-406b-baaa-6bba8784761c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج 1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1scWWVXX7mRK-P9FfTqUUTTAVxmrRlAVJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مفاهيم وادوات التحليل الاقتصادي', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/7380d2a8-4ec0-46fb-b3dc-8f57e1483d53', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/6b4309e7-c048-4093-8a55-ea25e73ef7e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/8b7f8d1c-35e0-4ecb-a888-c33bc91b7cab', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bbd6ad18-fa33-49a3-985a-ded7f1589c19', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'بنك الاسئله المتوقعه', NULL, 6, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'بنك الاسئله', 'link', '', 'external', 'https://drive.google.com/file/d/1ol4FSXj57BeHEhS5BWaLZAzznKQ_4IX8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'بنك الاسئله');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1UTrFmW0DFn_JFXVoo83VbFf_18SuSDnn/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/6a84c84b-24dc-4c2b-b816-01119cab98fd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a181f32c-ee8e-406a-ac46-6e53b52cefda', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/925606bc-3361-4b37-bc8b-f24f4c10aa0c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-146' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-147: باقة السوبر مقدمه في الاداره (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر مقدمه في الاداره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-147'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5c871842-457f-4930-a3e4-27583dee4a4b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1psxQyH5fH1CPVAr2fHr0MYHM36COyA_l/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c4a08399-c5ce-4fdc-ad21-771fd3ba69e2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/12d331fa-4ad5-4c2a-ba16-35919f4e5766', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/652c7c75-0b83-466d-86dd-cec3af39c604', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9cf5f007-edbe-47fa-9561-c2fa6aa66ad7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملخص', 'link', '', 'external', 'https://drive.google.com/file/d/16dWl_w1JQZ5O0Oq5ypWs0nC9wnZH20yQ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملخص');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/1539f715-3549-44cd-a1ef-847ab5de6a23', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/14z9LMdm8cwHV5eF6LrmHZMLgNfuCLVQG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/72ee8acf-0b46-455f-960c-2d5dc7208f9a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9a6dc283-650a-4074-91b2-74b836bb86e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/16JrZ4VjAwNOhOmIG-qtwGLC0qspGSJXP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a5ac28df-3726-4f47-a05d-285b543c3bb9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c96b53ae-d185-41e1-a0e9-b0432921615b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-147' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);

-- ===== sky-148: باقة السوبر فاينال مقدمه في الاداره (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال مقدمه في الاداره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-148'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5c871842-457f-4930-a3e4-27583dee4a4b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1psxQyH5fH1CPVAr2fHr0MYHM36COyA_l/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c4a08399-c5ce-4fdc-ad21-771fd3ba69e2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/12d331fa-4ad5-4c2a-ba16-35919f4e5766', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/652c7c75-0b83-466d-86dd-cec3af39c604', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9cf5f007-edbe-47fa-9561-c2fa6aa66ad7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16dWl_w1JQZ5O0Oq5ypWs0nC9wnZH20yQ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/1539f715-3549-44cd-a1ef-847ab5de6a23', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/14z9LMdm8cwHV5eF6LrmHZMLgNfuCLVQG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/72ee8acf-0b46-455f-960c-2d5dc7208f9a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9a6dc283-650a-4074-91b2-74b836bb86e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/16JrZ4VjAwNOhOmIG-qtwGLC0qspGSJXP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a5ac28df-3726-4f47-a05d-285b543c3bb9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c96b53ae-d185-41e1-a0e9-b0432921615b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-148' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);

-- ===== sky-149: باقة السوبر السلوك التنظيمي (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر السلوك التنظيمي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-149'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول تعريف السلوك', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f3b65a0a-33e6-40b2-96e5-348ed7fb97bd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1dLfTSbpWCdGeYuqXrlAfAioVnFAvbaid/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/a797d399-4617-43f6-8a1f-c1992cff98e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/abd00e3f-ffa0-42d6-951b-0c0746446bcb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/e75e698f-a961-4a28-9a51-3be494613cfb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/643c80e2-f906-4dec-92e4-56b1561cae4f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/585f5c7e-8a5b-44a8-a71b-a36fbbfc2545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1pNaLDP6jZ_zzF6yWFrnTorcF2Ij882hL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/63b2b7df-ce36-4012-b97f-a04622399946', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-149' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-150: باقة السوبر فاينال السلوك التنظيمي (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال السلوك التنظيمي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-150'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول تعريف السلوك التنظيمي', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f3b65a0a-33e6-40b2-96e5-348ed7fb97bd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1dLfTSbpWCdGeYuqXrlAfAioVnFAvbaid/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/a797d399-4617-43f6-8a1f-c1992cff98e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/abd00e3f-ffa0-42d6-951b-0c0746446bcb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/e75e698f-a961-4a28-9a51-3be494613cfb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/643c80e2-f906-4dec-92e4-56b1561cae4f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/585f5c7e-8a5b-44a8-a71b-a36fbbfc2545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1pNaLDP6jZ_zzF6yWFrnTorcF2Ij882hL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/63b2b7df-ce36-4012-b97f-a04622399946', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-150' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-151: باقة السوبر سيكولوجية الابداع (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر سيكولوجية الابداع', NULL, 0, now()
FROM courses c WHERE c.slug='sky-151'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( الذكاء الانساني  بين الاتباع والابداع )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1726bb16-9539-475f-9adb-c2756afad9ed', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/15C3yG8X3_Z3Tl2QKyH8bqz59eHa5hbMF/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/590dab7f-33b0-4c21-99bd-20aef8441cdc', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cd4abdcb-edd6-4b63-899b-c39232ac9da0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/86679ac1-92f6-4628-b428-77995a095cb3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1ecc03ba-d968-4383-85da-25429fe11d42', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LEA4lKSoDU0h-ATEbg6HXViF9-6snox7/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9fc94045-a0bd-4a45-95a5-190f0802e7ce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H_fGcJAEPWsxGzDzkNxZnIUrBfOibUNA/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-151' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-152: باقة السوبر فاينال سيكولوجية الابداع (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال سيكولوجية الابداع', NULL, 0, now()
FROM courses c WHERE c.slug='sky-152'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( الذكاء الانساني بين الاتباع والإبداع)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1726bb16-9539-475f-9adb-c2756afad9ed', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/15C3yG8X3_Z3Tl2QKyH8bqz59eHa5hbMF/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/590dab7f-33b0-4c21-99bd-20aef8441cdc', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cd4abdcb-edd6-4b63-899b-c39232ac9da0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/86679ac1-92f6-4628-b428-77995a095cb3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1ecc03ba-d968-4383-85da-25429fe11d42', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LEA4lKSoDU0h-ATEbg6HXViF9-6snox7/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9fc94045-a0bd-4a45-95a5-190f0802e7ce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H_fGcJAEPWsxGzDzkNxZnIUrBfOibUNA/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-152' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-153: باقة السوبر محاسبه اداريه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر محاسبه اداريه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-153'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة المبيعات+ الفصل النظري', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3b74deab-64b7-4da5-9636-b71af8ce8218', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1uX7u3TvwEIE2WCV_sblhXVWvTUpIWlS0/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة الانتاج', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e266ad80-3e4a-4572-8f07-9b9eaed89514', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة الاجور + المواد الخام', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8c9fe4c9-7c9b-4c39-beca-cc9606a215a1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, '(تحليل التكاليف ونقطه تعادل منتج )', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/521e08ac-9011-44ad-8bc0-9902a4415020', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f0c27d8c-558f-4905-b682-c856568eacef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/70a6bf84-fbf1-4bed-bf1a-587bc78afea8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد تيرم', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4885346-2beb-49f0-9cc1-b5d3f14c1ed6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه من بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d8afdf1d-be56-4919-9d53-520816211876', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1GqcNd9DvllV1I9Pn1k80UaxMtBnprvqZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5feddc79-7f09-4119-8b11-6639d67102c6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-153' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-154: باقة السوبر فاينال محاسبه اداريه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال محاسبه اداريه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-154'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
-- NOTE sky-154 lecture pos 0: extra video file skipped (attachments are Drive-only): المحاضره الخامسه (file id 1764, bunny)
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة المبيعات + الفصل النظري', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3b74deab-64b7-4da5-9636-b71af8ce8218', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1uX7u3TvwEIE2WCV_sblhXVWvTUpIWlS0/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة الانتاج', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e266ad80-3e4a-4572-8f07-9b9eaed89514', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة الاجور والمواد الخام', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8c9fe4c9-7c9b-4c39-beca-cc9606a215a1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ا(تحليل التكاليف ونقطه تعادل منتج ).', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/521e08ac-9011-44ad-8bc0-9902a4415020', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f0c27d8c-558f-4905-b682-c856568eacef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/70a6bf84-fbf1-4bed-bf1a-587bc78afea8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4885346-2beb-49f0-9cc1-b5d3f14c1ed6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d8afdf1d-be56-4919-9d53-520816211876', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1GqcNd9DvllV1I9Pn1k80UaxMtBnprvqZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5feddc79-7f09-4119-8b11-6639d67102c6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-154' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-155: باقة السوبر دراسة جدوي (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر دراسة جدوي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-155'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e9d5d826-323b-4d00-9bd0-0e9c3dadda59', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1RiNiv2jFScBI2lc5hP4tGeUfGDHjMsaJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/d1944f10-aa73-49e4-a2f6-28dccf2d6337', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3972f41c-380c-476d-9b0d-0192d5339bfa', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/90fc043e-14ee-4094-8ba1-d44da1067799', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bf40215b-a637-4df0-9a16-a66b11647860', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c252adee-48d3-4d86-bfb0-41207d8c4730', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'امتحانات جدوي', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'امتحانات', 'link', '', 'external', 'https://drive.google.com/file/d/1ptsrgaN6ueIMnj84RXwmCmLTQG3LKy-A/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'امتحانات');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الرابع', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cfcb95c1-4d98-4c1f-a248-03914e91812a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/27098994-b1b4-40f5-ac70-9c032449b346', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الخامس', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/faab18d6-63cc-4323-8340-e36059c02424', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 11, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1I8wTc_hIBs_HjUP3jP3A_Phb2BWEUxLb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-155' AND ch."order" = 0 AND l."order" = 11
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-156: باقة السوبر فاينال دراسة جدوي (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال دراسة جدوي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-156'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى جدوي', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e9d5d826-323b-4d00-9bd0-0e9c3dadda59', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1RiNiv2jFScBI2lc5hP4tGeUfGDHjMsaJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/d1944f10-aa73-49e4-a2f6-28dccf2d6337', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3972f41c-380c-476d-9b0d-0192d5339bfa', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/90fc043e-14ee-4094-8ba1-d44da1067799', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bf40215b-a637-4df0-9a16-a66b11647860', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c252adee-48d3-4d86-bfb0-41207d8c4730', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'امتحانات ميد', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'امتحانات', 'link', '', 'external', 'https://drive.google.com/file/d/1ptsrgaN6ueIMnj84RXwmCmLTQG3LKy-A/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'امتحانات');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الرابع', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cfcb95c1-4d98-4c1f-a248-03914e91812a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/27098994-b1b4-40f5-ac70-9c032449b346', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الخامس', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/faab18d6-63cc-4323-8340-e36059c02424', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 11, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1I8wTc_hIBs_HjUP3jP3A_Phb2BWEUxLb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-156' AND ch."order" = 0 AND l."order" = 11
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-157: باقة السوبر تقاير ماليه (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر تقاير ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-157'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e1d9702c-4f5f-41ca-b921-056afc681fb0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول القوائم المالية', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8d1abe7a-e808-4821-b0ea-c32b8ef0d339', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/49a53623-5642-4606-8415-e0f7ce77402d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/13bNyddpucrU6JHwtezGniO6WSF88BM5V/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9b2c186c-7c7c-44ae-86ec-3f966dd28e52', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9d595388-293f-47d8-840e-b36c3eee9ac5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/cf56c2fb-cab6-47bf-9305-f2437503b474', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qrMOoVmGN6emDgoAzO6DrCT-zoMUgRN_/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/20e420f3-d9c1-4596-ab4b-8984f5afa70d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-157' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-158: باقة السوبر فاينال تقارير ماليه (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال تقارير ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-158'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e1d9702c-4f5f-41ca-b921-056afc681fb0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الاول القوائم المالية', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8d1abe7a-e808-4821-b0ea-c32b8ef0d339', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/49a53623-5642-4606-8415-e0f7ce77402d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/13bNyddpucrU6JHwtezGniO6WSF88BM5V/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9b2c186c-7c7c-44ae-86ec-3f966dd28e52', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9d595388-293f-47d8-840e-b36c3eee9ac5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/cf56c2fb-cab6-47bf-9305-f2437503b474', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qrMOoVmGN6emDgoAzO6DrCT-zoMUgRN_/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/20e420f3-d9c1-4596-ab4b-8984f5afa70d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-158' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-159: باقة السوبر حوكمة شركات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر حوكمة شركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-159'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/0bdfdda9-302a-413c-aeeb-307d23a88f9c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1AI54zS9sgVY_t8E5vjovguEZ3EqVky7q/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/750e4882-945c-479e-ab9d-a673165082ae', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/d94e53c5-0790-4f95-ab92-db14e337e2dd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/8a35effc-2d6d-4169-ace9-0f01fbc8322a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/2a16a99c-40d1-4f08-bb98-2901cb0d5365', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1YY1hCKkIKdwNo3hsaInUYUWgIz7MJO5u/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c709f24c-002f-446c-a213-ed8c715df2f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-159' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-160: باقة السوبر فاينال حوكمة شركات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال حوكمة شركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-160'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/0bdfdda9-302a-413c-aeeb-307d23a88f9c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1AI54zS9sgVY_t8E5vjovguEZ3EqVky7q/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/750e4882-945c-479e-ab9d-a673165082ae', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/d94e53c5-0790-4f95-ab92-db14e337e2dd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/8a35effc-2d6d-4169-ace9-0f01fbc8322a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/2a16a99c-40d1-4f08-bb98-2901cb0d5365', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1YY1hCKkIKdwNo3hsaInUYUWgIz7MJO5u/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c709f24c-002f-446c-a213-ed8c715df2f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-160' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-161: باقة السوبر مؤسسات ماليه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر مؤسسات ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-161'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الخزينه جزء البنوك', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f5ae747-474e-4df7-b004-78df0074671f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1gzs4B0FHKaFSRYGGwwvRlEYFeW84reo0/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c6cf420c-818d-4759-9c10-36822fd41dce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, '(المحاسبه فى منشات متتعدده الاقسام).', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5a0edf60-4b6d-4d96-8b75-919120b753e9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0d26614e-700b-4312-a702-31096ad0d1af', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f67b9102-20ce-4250-95b9-638f7194272a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/050c6364-a82e-41d6-8225-ccab18cd7e95', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5da88543-f514-4268-97de-8f3c2852d026', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/19x4Qh6T7eKkttjh5DmKuJ3VLOkC6zFJz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4de1d89-b4e0-4776-96f5-cae1328a21ca', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1015e6c3-3047-4b2d-81fb-7b9e7be41102', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-161' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-162: باقة السوبر فاينال مؤسسات ماليه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال مؤسسات ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-162'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الخزينه قسم البنوك', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f5ae747-474e-4df7-b004-78df0074671f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1gzs4B0FHKaFSRYGGwwvRlEYFeW84reo0/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c6cf420c-818d-4759-9c10-36822fd41dce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, '(المحاسبه فى منشات متتعدده الاقسام).', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5a0edf60-4b6d-4d96-8b75-919120b753e9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0d26614e-700b-4312-a702-31096ad0d1af', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f67b9102-20ce-4250-95b9-638f7194272a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/050c6364-a82e-41d6-8225-ccab18cd7e95', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5da88543-f514-4268-97de-8f3c2852d026', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/19x4Qh6T7eKkttjh5DmKuJ3VLOkC6zFJz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4de1d89-b4e0-4776-96f5-cae1328a21ca', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1015e6c3-3047-4b2d-81fb-7b9e7be41102', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-162' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-163: باقة السوبر محاسبه حكوميه (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر محاسبه حكوميه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-163'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الاجور ( جزء قيود اليوميه)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/73f2182a-dcdb-4692-9ecd-c1a294b99d68', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1GzLZ9cd8h2C0oOKGd7kDYejn0y-xWHZ4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الاطار النظري والموازنه العامه للدول', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/82225ac9-f97c-4c32-862c-22efba9befb3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/91e5f0d4-b915-47be-af22-edcb1569338f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'محاسبه حكوميه (طبيعه المحاسبه فى الوحدات الاداريه).mp4', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6ce07534-3aa4-49c0-8996-76a94adff6fe', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'قيود الايرادات وفصل نظرى', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/86f32e83-7347-4711-b1a8-cc2ad6eb9b6b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه الموزانه العامه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6669f745-0180-4bdb-972d-a21a3dd597e1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9e95a19c-5bcc-46af-8545-8d41cad93e05', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/800a1ec8-6a76-4d09-a6d9-a3332dd0f545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H2JZXjsoTHEFkVx_GNDZcz6W0VgQSo10/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8b883495-aef8-42ef-a667-80d63f7250e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3e6ffedd-3a18-4c29-bd78-6eafa67c66f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-163' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);

-- ===== sky-164: باقة السوبر فاينال محاسبه حكوميه (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال محاسبه حكوميه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-164'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الاجور جزء قيود اليوميه', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/73f2182a-dcdb-4692-9ecd-c1a294b99d68', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1GzLZ9cd8h2C0oOKGd7kDYejn0y-xWHZ4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/91e5f0d4-b915-47be-af22-edcb1569338f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الاطار النظري والموازنه العامه للدول', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/82225ac9-f97c-4c32-862c-22efba9befb3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'محاسبه حكوميه (طبيعه المحاسبه فى الوحدات الاداريه).mp4', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6ce07534-3aa4-49c0-8996-76a94adff6fe', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'قيود الايرادات وفصل نظرى', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/86f32e83-7347-4711-b1a8-cc2ad6eb9b6b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه الموازنه العامه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6669f745-0180-4bdb-972d-a21a3dd597e1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9e95a19c-5bcc-46af-8545-8d41cad93e05', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/800a1ec8-6a76-4d09-a6d9-a3332dd0f545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H2JZXjsoTHEFkVx_GNDZcz6W0VgQSo10/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8b883495-aef8-42ef-a667-80d63f7250e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 11, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3e6ffedd-3a18-4c29-bd78-6eafa67c66f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-164' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);

-- ===== sky-165: باقة السوبر احصاء (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر احصاء', NULL, 0, now()
FROM courses c WHERE c.slug='sky-165'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى ( مقاييس النزعة المركزيه)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b0ef2cc8-f4eb-4a5d-8e12-fba5623ba43e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه ( الوسط الحسابي + الانحراف المعياري + التباين )', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a80f9c50-21fa-4086-ad3f-9ad162d447e0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1Z-mKB4nMKaizQrG4MVm03JNfrg6MmaWk/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/db1e0028-045b-4a44-85a1-1aae69e78c23', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bd87c62e-a712-4e06-898e-6a4ff9a851ef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e03bfe03-e8e1-4fa3-a0e8-c679207dcfbb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c417322b-4f78-4cf7-aa7d-262e21a5214e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/5e164894-51b7-42b7-914a-00d046d81d61', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة مراجعة', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1S3dmthV6gl1lVdosrCymHnGwPrVxTH-O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/2eaf7211-4012-409d-9997-aa51b768acfd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'توزيع بواسون', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/afab9599-5d3f-4049-bc3c-b3426a541a75', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 11, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/10TaC5SIS_aFAmjHOM65PJG09GUrXK9EK/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-165' AND ch."order" = 0 AND l."order" = 11
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-166: باقة السوبر فاينال احصاء (12 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال احصاء', NULL, 0, now()
FROM courses c WHERE c.slug='sky-166'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى ( مقاييس النزعة المركزيه )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b0ef2cc8-f4eb-4a5d-8e12-fba5623ba43e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الوسط الحسابي+ الانحراف المعياري+ التباين', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a80f9c50-21fa-4086-ad3f-9ad162d447e0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1Z-mKB4nMKaizQrG4MVm03JNfrg6MmaWk/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/db1e0028-045b-4a44-85a1-1aae69e78c23', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bd87c62e-a712-4e06-898e-6a4ff9a851ef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e03bfe03-e8e1-4fa3-a0e8-c679207dcfbb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c417322b-4f78-4cf7-aa7d-262e21a5214e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/5e164894-51b7-42b7-914a-00d046d81d61', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة', 'link', '', 'external', 'https://drive.google.com/file/d/1S3dmthV6gl1lVdosrCymHnGwPrVxTH-O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/2eaf7211-4012-409d-9997-aa51b768acfd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'توزيع بواسون', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/afab9599-5d3f-4049-bc3c-b3426a541a75', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 11, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 11);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/10TaC5SIS_aFAmjHOM65PJG09GUrXK9EK/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-166' AND ch."order" = 0 AND l."order" = 11
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-167: باقة السوبر تامينات تجاريه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر تامينات تجاريه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-167'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1iTTzN5XMD0j1v10oiqapIGlUw_fHFTx8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول تامين علي الحياه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/766212e0-132a-4dbe-a073-06e34e53cd66', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/914c71af-d740-4e82-a47e-1134d74857d2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bf330304-49ef-4bc5-8065-e80f051a34be', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c4b4e0ee-645d-4c98-b22c-e38d44ae9a02', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/2fe1e384-0a7d-4f92-b5fa-511a959b063b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/7c80d95a-9436-4553-b766-875872aa3ace', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/dcd91882-5553-423b-87b0-f436656d9085', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1vx4TqVdSkEqn1IR20XZM7w0tu43npjVZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qWJxz2K0d5nkP1hcdozXibpuO5MHXzk4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع والثامن', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f3c18ae-2629-4b57-90d9-e524d78e7b62', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل التاسع', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a6db3be0-535f-4a61-92b0-119a11786e90', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-167' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-168: باقة السوبر فاينال تامينات تجاريه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال تامينات تجاريه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-168'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول تامين علي الحياه', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/766212e0-132a-4dbe-a073-06e34e53cd66', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1iTTzN5XMD0j1v10oiqapIGlUw_fHFTx8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/914c71af-d740-4e82-a47e-1134d74857d2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bf330304-49ef-4bc5-8065-e80f051a34be', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c4b4e0ee-645d-4c98-b22c-e38d44ae9a02', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/2fe1e384-0a7d-4f92-b5fa-511a959b063b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/7c80d95a-9436-4553-b766-875872aa3ace', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/dcd91882-5553-423b-87b0-f436656d9085', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1vx4TqVdSkEqn1IR20XZM7w0tu43npjVZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qWJxz2K0d5nkP1hcdozXibpuO5MHXzk4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع والثامن', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f3c18ae-2629-4b57-90d9-e524d78e7b62', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل التاسع', NULL, 10, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a6db3be0-535f-4a61-92b0-119a11786e90', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-168' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);

-- ===== sky-169: باقة السوبر ماليه عامه (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر ماليه عامه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-169'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/7551073b-72ea-4413-9aa5-35fc399ae2e7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ماليه عامه', 'link', '', 'external', 'https://drive.google.com/file/d/1QXi-cwnqWFR76XoDdmT1g8idN9u3TQ4O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ماليه عامه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1xFCwIBjn3eJs3UakcrJ-1vKsPsjtzRpD/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/cb39854b-2b54-40d2-bebe-73d133d80f5e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/54212a86-a66b-4e93-8c8d-26448efc7780', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/ffbead5a-fc28-403a-8041-7f3456802786', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1k_Y5pnZbracfBzHRwLqa8CDIxml5M5bw/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bf705001-38be-4f98-ba44-d52aa0be80c9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-169' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-170: باقة السوبر فاينال ماليه عامه (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال ماليه عامه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-170'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/7551073b-72ea-4413-9aa5-35fc399ae2e7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1QXi-cwnqWFR76XoDdmT1g8idN9u3TQ4O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1xFCwIBjn3eJs3UakcrJ-1vKsPsjtzRpD/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/cb39854b-2b54-40d2-bebe-73d133d80f5e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/54212a86-a66b-4e93-8c8d-26448efc7780', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/ffbead5a-fc28-403a-8041-7f3456802786', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المراجعه', 'link', '', 'external', 'https://drive.google.com/file/d/1k_Y5pnZbracfBzHRwLqa8CDIxml5M5bw/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المراجعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bf705001-38be-4f98-ba44-d52aa0be80c9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-170' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-171: باقة السوبر رياده الأعمال (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر رياده الأعمال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-171'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول توصيف مشكلة البطاله', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/322d0b06-63f2-45b5-81fd-f66edef590a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/12DcXf_lLt9CQnpKoCOyg2peOJGk0xQNB/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/71276e1b-402c-44c7-9545-d67eabb1e235', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/baf60c82-b0c8-47d4-8ad2-fb1301ff6cc1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/9c668cc4-d939-4813-8549-4c5a17fc09e9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/0005b58a-0a1c-42aa-9d2c-845023dd2a0a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 6, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1u9OFMHSBrkBOsjmWG2N0d3IAkhfDAheg/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-171' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-172: باقة السوبر فاينال رياده الأعمال (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال رياده الأعمال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-172'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول توصيف مشكلة البطاله', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/322d0b06-63f2-45b5-81fd-f66edef590a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/12DcXf_lLt9CQnpKoCOyg2peOJGk0xQNB/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/71276e1b-402c-44c7-9545-d67eabb1e235', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/baf60c82-b0c8-47d4-8ad2-fb1301ff6cc1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/9c668cc4-d939-4813-8549-4c5a17fc09e9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1u9OFMHSBrkBOsjmWG2N0d3IAkhfDAheg/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/0005b58a-0a1c-42aa-9d2c-845023dd2a0a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-172' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-173: باقة السوبر اداره عمليات وانتاج (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر اداره عمليات وانتاج', NULL, 0, now()
FROM courses c WHERE c.slug='sky-173'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/37ef8f5a-4330-436c-93d9-9806c3553f4c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1_GssYB8oCnFIgYgQfswH-1GUJlXugu6t/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/72834c44-95d1-4e94-b741-76988c16b65b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/f3e4945a-c1bb-42c1-aa90-2252a5924df4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/645cd962-7b46-4659-8c70-c7cc9c02ea28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9c9d1f55-63d5-48ac-93e8-e4fdfbbad13b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-173' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-174: باقة السوبر فاينال إدارة عمليات وانتاج (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال إدارة عمليات وانتاج', NULL, 0, now()
FROM courses c WHERE c.slug='sky-174'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/37ef8f5a-4330-436c-93d9-9806c3553f4c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1_GssYB8oCnFIgYgQfswH-1GUJlXugu6t/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/72834c44-95d1-4e94-b741-76988c16b65b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/f3e4945a-c1bb-42c1-aa90-2252a5924df4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/645cd962-7b46-4659-8c70-c7cc9c02ea28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9c9d1f55-63d5-48ac-93e8-e4fdfbbad13b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-174' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-175: باقة السوبر ادارة سلسلة التوريد (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر ادارة سلسلة التوريد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-175'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/587a2244-8b75-4870-b91a-a32fe9610800', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1jwwpk4w3_o9EVBPM20FlA46vonT2zAq6/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/48a1d013-e574-4e61-b58f-d5abe95ef27a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/a66c5681-06db-41f3-80d8-05e4532d4525', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/e1e3efc2-51ed-4487-b87b-34eb97c78b14', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/6d2a9084-1ef2-41a5-a5d1-14dea8122644', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-175' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-176: باقة السوبر فاينال إدارة سلسلة توريد (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال إدارة سلسلة توريد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-176'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/587a2244-8b75-4870-b91a-a32fe9610800', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1jwwpk4w3_o9EVBPM20FlA46vonT2zAq6/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/48a1d013-e574-4e61-b58f-d5abe95ef27a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/a66c5681-06db-41f3-80d8-05e4532d4525', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/e1e3efc2-51ed-4487-b87b-34eb97c78b14', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/6d2a9084-1ef2-41a5-a5d1-14dea8122644', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-176' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-177: باقة السوبر فاينال إدارة الأعمال الصغيره (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال إدارة الأعمال الصغيره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-177'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/32b9b10a-19af-4235-9c2c-6cf89b6d3e78', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/70f6616f-7a02-4d6d-b01d-3afad4e5c396', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1EomUEgSeJwLkWC9kSLo_tkwPb_EzQgNo/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c1598b66-30eb-491f-b419-f67bc9e0fa1d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fb3283bf-c543-4591-9619-4dfb0f72eb32', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1Ma41l8M6KLU9PbC9GoMUGrnhauSwRkXk/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b5bee572-5563-4012-8e13-c998f109ad7a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5a200576-819d-4263-aeea-4ae28ff6c716', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/21b38dbd-c765-4392-92e0-1c81093c1fac', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-177' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-178: باقة السوبر ادارة الاعمال الصغيره (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر ادارة الاعمال الصغيره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-178'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/32b9b10a-19af-4235-9c2c-6cf89b6d3e78', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/70f6616f-7a02-4d6d-b01d-3afad4e5c396', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1EomUEgSeJwLkWC9kSLo_tkwPb_EzQgNo/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c1598b66-30eb-491f-b419-f67bc9e0fa1d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fb3283bf-c543-4591-9619-4dfb0f72eb32', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1Ma41l8M6KLU9PbC9GoMUGrnhauSwRkXk/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b5bee572-5563-4012-8e13-c998f109ad7a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5a200576-819d-4263-aeea-4ae28ff6c716', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/21b38dbd-c765-4392-92e0-1c81093c1fac', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-178' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-179: باقة السوبر اتصالات تسويقيه (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر اتصالات تسويقيه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-179'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/c3a574c1-33f4-4e76-8483-d931a119d352', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-179' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LRGNdvM4y1xhS5xn2_0WRfXnhmi9lJhr/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-179' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/46147d05-8dd8-4a06-b2a8-e0202077b82d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-179' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-179' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1ptSpJ3xUuSCPrY5MfMBvaLmBYmlzIO9P/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-179' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/ab145473-38d4-4f75-9706-5038b366d66d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-179' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-180: باقة السوبر فاينال اتصالات تسويقيه (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال اتصالات تسويقيه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-180'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/c3a574c1-33f4-4e76-8483-d931a119d352', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-180' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LRGNdvM4y1xhS5xn2_0WRfXnhmi9lJhr/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-180' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-180' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1ptSpJ3xUuSCPrY5MfMBvaLmBYmlzIO9P/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-180' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/46147d05-8dd8-4a06-b2a8-e0202077b82d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-180' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/ab145473-38d4-4f75-9706-5038b366d66d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-180' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-181: باقة السوبر سلوك المشتري (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر سلوك المشتري', NULL, 0, now()
FROM courses c WHERE c.slug='sky-181'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b2afacb1-bfd7-4f9e-a087-69b4c760c270', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/167d864b-d8cc-4e86-bf3c-252b889ab9c3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/14c5ccfa-8990-433e-9b1d-1dfde7799cba', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/572480d2-3677-461d-bc62-43bf8ee39973', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/692bd4a4-1be6-4cb9-bf24-2e31f0b83344', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/edb05359-a77c-4047-a158-38514d05ed28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3cfeb9a0-7343-4770-a7d1-2e647d9f59db', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3b57c27a-8f69-4fdc-870f-a161637cc068', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-181' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);

-- ===== sky-182: باقة السوبر محاسبه شركات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر محاسبه شركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-182'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( تكوين شركات)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/67770abd-ba44-4c2a-a1d1-c62861a9987c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الملزمه الاولي', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1sZIi1ChCMODs89iOl8NH1kpWd1rLKCWD/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5e89d61f-a1ed-4329-8a5d-541989807c0f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d7aa6088-c2b4-445c-a95e-9391df9c9435', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1lpIcVe8lyzu0mawW59JhNGEOaYKhi9lT/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8179eb1c-52ad-46dc-a69d-f421828ad6db', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'الرابعه', 'link', '', 'external', 'https://drive.google.com/file/d/1hYfkHhps_8ay7o2Y0H66zjXMaALmg12p/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'الرابعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'لايف الميد', NULL, 5, 0, false, NULL, 'youtube', 'https://youtu.be/uY4eYlI9z8I', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1W87x2b7qZxcJOE_5hiBwjnAp7cZAaARa/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/217f44cf-9e93-4c65-8bdb-6948e9b48fb9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/10Bxcd4F-BTgAuW8FrvybeXla2J4av206/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-182' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-183: باقة السوبر فاينال محاسبه شركات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال محاسبه شركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-183'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( تكوين شركات )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/67770abd-ba44-4c2a-a1d1-c62861a9987c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الملزمه الاولي', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1sZIi1ChCMODs89iOl8NH1kpWd1rLKCWD/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5e89d61f-a1ed-4329-8a5d-541989807c0f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d7aa6088-c2b4-445c-a95e-9391df9c9435', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1lpIcVe8lyzu0mawW59JhNGEOaYKhi9lT/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8179eb1c-52ad-46dc-a69d-f421828ad6db', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1hYfkHhps_8ay7o2Y0H66zjXMaALmg12p/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'لايف مراجعة الميد', NULL, 5, 0, false, NULL, 'youtube', 'https://youtu.be/uY4eYlI9z8I', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1W87x2b7qZxcJOE_5hiBwjnAp7cZAaARa/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/217f44cf-9e93-4c65-8bdb-6948e9b48fb9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/10Bxcd4F-BTgAuW8FrvybeXla2J4av206/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-183' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-184: باقة السوبر مبادئ الاحصاء (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر مبادئ الاحصاء', NULL, 0, now()
FROM courses c WHERE c.slug='sky-184'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/6228853d-529e-45eb-adb2-261dea6a1b40', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1oFEjPslKmeQGJvc0Rlu_sa3DUKdsUZbU/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/760eec09-113d-487b-8798-22634a3a7c2f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1-GJ9rGd54PFkW5kl5qCjBm1JEWU_TZpL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/5497e525-447d-4a21-8d33-9758cb5a1f59', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1v3o5wzJH5858jlgLKV_l1hqeJ1uvtj7W/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a69aceb2-64d2-4a85-a69b-27ee4b3cb06c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1wqOfqr7xwxY-I-az9GnbnP_bqEIgkKF4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/319626a0-ccd6-4e4b-8964-25aedc06a568', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a9d28aaa-368d-4e5f-a838-d84d399c4aee', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1nqTFL8xc14Tx1esRW1rRsznsoChtCiWZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/34dcb021-754b-4367-b022-ec58bfc34175', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/4535273e-6ded-4d48-ae37-384b60965636', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16i6zIeAdq2kFm9EMbDBbSJ6Zh3qB8nmg/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-184' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-185: باقة السوبر فاينال مبادئ الاحصاء (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال مبادئ الاحصاء', NULL, 0, now()
FROM courses c WHERE c.slug='sky-185'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/6228853d-529e-45eb-adb2-261dea6a1b40', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1w7vEMobNMy8fsvqgNh-nlUvy2rWef6Y_/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/760eec09-113d-487b-8798-22634a3a7c2f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1-GJ9rGd54PFkW5kl5qCjBm1JEWU_TZpL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/5497e525-447d-4a21-8d33-9758cb5a1f59', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1v3o5wzJH5858jlgLKV_l1hqeJ1uvtj7W/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a69aceb2-64d2-4a85-a69b-27ee4b3cb06c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1wqOfqr7xwxY-I-az9GnbnP_bqEIgkKF4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/319626a0-ccd6-4e4b-8964-25aedc06a568', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a9d28aaa-368d-4e5f-a838-d84d399c4aee', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1nqTFL8xc14Tx1esRW1rRsznsoChtCiWZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المخاصره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/34dcb021-754b-4367-b022-ec58bfc34175', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/4535273e-6ded-4d48-ae37-384b60965636', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16i6zIeAdq2kFm9EMbDBbSJ6Zh3qB8nmg/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-185' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-186: باقة السوبر الاقتصاد الكلي (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر الاقتصاد الكلي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-186'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول (المفاهيم الأساسية والتدفق الدائري)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/423e55fb-afff-4e4d-a9c5-e6e98cdeb50c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f71ef821-9c9e-4459-9dc1-2e9429fee4e6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1cbGgmF6DxbTvnOLu7SxPTUnHvbNSKw1T/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/a6234993-840a-41cc-af0e-8bf2bcf79b8b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1nBrrhDzBkOv2c5XJk7Z-3RM7OJC3E_Ud/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/1d57dae4-972b-4652-8bed-aa94bee600a8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1egoGdqrUxw8Vzp5phv3w56Hh46o5dWMz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/d29d3659-76a6-4bd3-8637-f9ff6c6f756c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/14O4e5zbGjvBfKPuFmiPoFIX5y9kU03Hb/view?usp=drivesdk0p.mp4', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/7ce1ba16-4c22-40aa-8b8d-cf6b863cea6b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1UDzY44r5b_c2r66WMau7Y7N9fCA1fQ-b/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/4c207db0-c5fc-49cb-b0de-a97d09b3f281', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/b134541f-def1-4603-a776-4cafbeb22bfe', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1l_foD70Wh8LVCjg_xKjSF6i9sQBWxI1g/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره التاسعه', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/9dfa4941-efc1-457c-911e-8e914ee65efa', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-186' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-187: باقة السوبر فاينال الاقتصاد الكلي (10 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال الاقتصاد الكلي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-187'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( المفاهيم الأساسية والتدفق الدائري)', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/423e55fb-afff-4e4d-a9c5-e6e98cdeb50c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه المحاضره الاولى', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1ivL6x3lPSnHK82TwvwcCnq1PYgbw-uuD/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f71ef821-9c9e-4459-9dc1-2e9429fee4e6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1cbGgmF6DxbTvnOLu7SxPTUnHvbNSKw1T/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/a6234993-840a-41cc-af0e-8bf2bcf79b8b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'الثالثه', 'link', '', 'external', 'https://drive.google.com/file/d/1nBrrhDzBkOv2c5XJk7Z-3RM7OJC3E_Ud/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'الثالثه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/1d57dae4-972b-4652-8bed-aa94bee600a8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1egoGdqrUxw8Vzp5phv3w56Hh46o5dWMz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/d29d3659-76a6-4bd3-8637-f9ff6c6f756c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/14O4e5zbGjvBfKPuFmiPoFIX5y9kU03Hb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/7ce1ba16-4c22-40aa-8b8d-cf6b863cea6b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1UDzY44r5b_c2r66WMau7Y7N9fCA1fQ-b/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/4c207db0-c5fc-49cb-b0de-a97d09b3f281', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/b134541f-def1-4603-a776-4cafbeb22bfe', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1l_foD70Wh8LVCjg_xKjSF6i9sQBWxI1g/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره التاسعه', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/9dfa4941-efc1-457c-911e-8e914ee65efa', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-187' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);

-- ===== sky-188: باقة السوبر ادارة الانتاج (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر ادارة الانتاج', NULL, 0, now()
FROM courses c WHERE c.slug='sky-188'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/7764a262-fd6f-4f51-9ee8-81aae2ae3ad6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1W_NJnvesvKgia5O7qs_Bdm8OhjsqBaJ1/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1dce0d79-056a-4783-8875-9e42941d1202', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1NYENzf4fye5cTk38Ajj9T8_g866kkPPE/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1709fd54-b694-4612-a0e1-e698a5ef45cb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1NYENzf4fye5cTk38Ajj9T8_g866kkPPE/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/41a2de08-aa62-438b-a42a-eae1fc4e60df', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/13pd7JMVvN_b9IO3jYcUyGah3iRNryVHU/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/d3977e22-8154-4e4c-b3a1-e75dc2e65c72', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/11NCrxw2eUiugu0vC6xyE2YW3mA-r0eV2/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/d45ba579-8b4e-4950-8a6a-4b65f81e15c6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/15kpK6otSXwojRPV5u3INJl0KryuroxKZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/82912eae-9820-4d00-96ad-381c6c28d3c4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-188' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);

-- ===== sky-189: باقة السوبر فاينال إدارة الانتاج (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال إدارة الانتاج', NULL, 0, now()
FROM courses c WHERE c.slug='sky-189'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/7764a262-fd6f-4f51-9ee8-81aae2ae3ad6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1W_NJnvesvKgia5O7qs_Bdm8OhjsqBaJ1/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1dce0d79-056a-4783-8875-9e42941d1202', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16wg0icFguqXrihqwO1I187uI91Jfip7z/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1709fd54-b694-4612-a0e1-e698a5ef45cb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'المحاضره الثالثه', 'link', '', 'external', 'https://drive.google.com/file/d/1NYENzf4fye5cTk38Ajj9T8_g866kkPPE/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'المحاضره الثالثه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/41a2de08-aa62-438b-a42a-eae1fc4e60df', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/13pd7JMVvN_b9IO3jYcUyGah3iRNryVHU/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/d3977e22-8154-4e4c-b3a1-e75dc2e65c72', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/11NCrxw2eUiugu0vC6xyE2YW3mA-r0eV2/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/d45ba579-8b4e-4950-8a6a-4b65f81e15c6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/15kpK6otSXwojRPV5u3INJl0KryuroxKZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/13131569-aa22-4ea7-a713-ac012282207e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/82912eae-9820-4d00-96ad-381c6c28d3c4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-189' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);

-- ===== sky-190: باقة السوبر قانون تجاري (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر قانون تجاري', NULL, 0, now()
FROM courses c WHERE c.slug='sky-190'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/918b3869-b7db-4ae4-bbc9-932c2dc6d704', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-190' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1r0oBNXwo2FD2gZpC3Ks8veKjLYrJ-i-U/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-190' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/dd9ef902-8e8e-47a1-9f2f-b009e5b464ef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-190' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1FAKRzyjLha1BLfWcC0fc9126LWCkLXSG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-190' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c19d8da0-e39f-447f-bda6-6df7f881ed7e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-190' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LGt3IHD0vv4xgTKQkH4EgRj2Bcs66dVY/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-190' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-191: باقة السوبر فاينال قانون تجاري (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال قانون تجاري', NULL, 0, now()
FROM courses c WHERE c.slug='sky-191'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/918b3869-b7db-4ae4-bbc9-932c2dc6d704', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-191' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1r0oBNXwo2FD2gZpC3Ks8veKjLYrJ-i-U/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-191' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/dd9ef902-8e8e-47a1-9f2f-b009e5b464ef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-191' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1FAKRzyjLha1BLfWcC0fc9126LWCkLXSG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-191' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c19d8da0-e39f-447f-bda6-6df7f881ed7e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-191' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LGt3IHD0vv4xgTKQkH4EgRj2Bcs66dVY/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-191' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-192: باقة السوبر ادارة التسويق (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر ادارة التسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-192'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مقدمة عن علم التسويق', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/4fa1bf8e-72f3-4b6c-93d7-1df8874cfb8b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/eeeb9e2c-46fd-4aa8-ad73-e58ded87647b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1dooiEXCrJaBRUXgp7Hk64NMdOENSK17j/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9aeb259c-9acf-4736-b876-414bbdfbe575', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1Zj1A0EkK2C-PS3rXtCDk3f6vHZ2F6U50/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/0e6becaf-f75d-497b-abed-54faa8719919', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1z37m5ARJYZzsXdNHBwvhus20VYTe9Hm9/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/8c30d10d-f783-4d19-9cbd-54b936e5ba84', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1HnInxcFj2AEU51nA7M8UwNvBfHREdt5P/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-192' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-193: باقة السوبر فاينال اداره التسويق (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال اداره التسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-193'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مقدمة تعريفيه عن التسويق', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/4fa1bf8e-72f3-4b6c-93d7-1df8874cfb8b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/eeeb9e2c-46fd-4aa8-ad73-e58ded87647b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1dooiEXCrJaBRUXgp7Hk64NMdOENSK17j/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9aeb259c-9acf-4736-b876-414bbdfbe575', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1Zj1A0EkK2C-PS3rXtCDk3f6vHZ2F6U50/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/0e6becaf-f75d-497b-abed-54faa8719919', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1z37m5ARJYZzsXdNHBwvhus20VYTe9Hm9/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/8c30d10d-f783-4d19-9cbd-54b936e5ba84', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1HnInxcFj2AEU51nA7M8UwNvBfHREdt5P/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-193' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-194: باقة السوبر تمويل الشركات (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر تمويل الشركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-194'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى (اداوت تمويل قصيره الاجل )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4aa1dea-2729-446e-af4f-a449c8188ebc', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1iWa-UIx5PFcMloJGh7nBhBnyfPOehOY9/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d9383d4b-98de-4124-afe9-41a43e10bb79', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/722a7256-4434-4a8d-ad0b-f26da95c46d9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1rPorMNpoODfF_ws7i4WWNfI7M0nFuyNP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه الفصل الرابع', NULL, 4, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه الفصل الرابع', 'link', '', 'external', 'https://drive.google.com/file/d/1sZ4bRAaUmXYRQ8kcaR18QMA-BseAW67H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه الفصل الرابع');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/54c525d0-da0e-454b-bbe1-b0fe23317336', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/974f1625-52be-4750-a36f-68e73896421f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3a8286ae-4880-430b-a569-b8848d5164ea', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/11LVSQDxOFx4RDgSO894Gsm1mrIDrsco7/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-194' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-195: باقة السوبر فاينال تمويل شركات (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال تمويل شركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-195'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى (اداوت تمويل قصيره الاجل )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4aa1dea-2729-446e-af4f-a449c8188ebc', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المحاضره الاولى', 'link', '', 'external', 'https://drive.google.com/file/d/1iWa-UIx5PFcMloJGh7nBhBnyfPOehOY9/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المحاضره الاولى');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d9383d4b-98de-4124-afe9-41a43e10bb79', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/722a7256-4434-4a8d-ad0b-f26da95c46d9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة الفصل الرابع', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة الفصل الرابع', 'link', '', 'external', 'https://drive.google.com/file/d/1sZ4bRAaUmXYRQ8kcaR18QMA-BseAW67H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة الفصل الرابع');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 4, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1rPorMNpoODfF_ws7i4WWNfI7M0nFuyNP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/54c525d0-da0e-454b-bbe1-b0fe23317336', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/974f1625-52be-4750-a36f-68e73896421f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3a8286ae-4880-430b-a569-b8848d5164ea', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/11LVSQDxOFx4RDgSO894Gsm1mrIDrsco7/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-195' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-196: باقة السوبر بحوث تسويق (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر بحوث تسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-196'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/795b8a30-9595-4c09-a19d-1e6927655736', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-196' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/e2a204ec-895c-4097-9a5e-180b032d9c26', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-196' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b0cacaff-7be6-40c7-9eb4-5fcf0f06c2ab', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-196' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-197: باقة السوبر فاينال بحوث التسويق (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال بحوث التسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-197'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/795b8a30-9595-4c09-a19d-1e6927655736', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-197' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/e2a204ec-895c-4097-9a5e-180b032d9c26', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-197' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-197' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-198: باقة السوبر فاينال سلوك المشتري (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة السوبر فاينال سلوك المشتري', NULL, 0, now()
FROM courses c WHERE c.slug='sky-198'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b2afacb1-bfd7-4f9e-a087-69b4c760c270', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثاني', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/167d864b-d8cc-4e86-bf3c-252b889ab9c3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/14c5ccfa-8990-433e-9b1d-1dfde7799cba', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/572480d2-3677-461d-bc62-43bf8ee39973', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/692bd4a4-1be6-4cb9-bf24-2e31f0b83344', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/edb05359-a77c-4047-a158-38514d05ed28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3cfeb9a0-7343-4770-a7d1-2e647d9f59db', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3b57c27a-8f69-4fdc-870f-a161637cc068', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-198' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);

-- ===== sky-199: اصول محاسبه 1 (10 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'اصول محاسبه 1', NULL, 0, now()
FROM courses c WHERE c.slug='sky-199'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/85d8e698-533e-49bf-be33-76eb2ee2e500', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1B0Z_V81jAKpsiPlxmrJSF0A4wWLheZt4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/059637bb-8045-4ee7-9813-309ea1a1423e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1tGyLxOLD7o1jaD_fEilocjh6JO40jCyA/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/348b6978-3763-4e21-a33b-e3a9201fced4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1of5oCBs5VzEUMeS22n-pCLHXPqxDsWiJ/view?usp=drive_link', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/835da923-a0e4-48c9-8e15-edd6d42de496', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1caWnpIbhYTNoCp9g2riIxrlkLMxYpi8Z/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/14c99e5a-2849-41da-bac0-0348c31c692c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1yGCqyWgXoM32VP4aQvLpZ8kgL_VBS8HO/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/74ae416c-6201-4950-b422-bf29b3bb5eb2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1T_rQJ95-qwCBYcAYKuBYU0z5mLQ8oRH4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/b1eddb3f-4756-49d6-9ba0-3bedc68bac4c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/bf4c5481-18ea-4851-b008-0edba9cee960', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره التاسعه', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e7fe0a0b-10a4-41b2-ae5b-34e77d3cfd47', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره العاشره', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/efaa86e3-a2f1-41f0-b59f-72b2e200e5d1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-199' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);

-- ===== sky-200: رياضيات الاعمال (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'رياضيات الاعمال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-200'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/50ac46ec-9e5d-41b5-9086-2c92d12266eb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1UjM_aoLl1rp8ggzD7mJEVxrAmxefhLyp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه جديد', 'link', '', 'external', 'https://drive.google.com/file/d/1DmMQnBNRmMWx8Z9R88Judhsx-U9HTlxL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه جديد');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/87028bf6-396d-4a3f-86d2-131411e6fd49', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16pggL9Ohh5sfAOdRyOfxE8mNJpnY4SfG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/45dd0bd7-e4f9-4d18-b092-8652f67f6767', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'الثانيه', 'link', '', 'external', 'https://drive.google.com/file/d/1p79xPOBaPqhQDUVah61XJTDloEQWicAj/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'الثانيه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e7c009c8-0480-412e-bbf4-61b3eebfd365', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16pggL9Ohh5sfAOdRyOfxE8mNJpnY4SfG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/45f1b4fb-fe5f-439e-a814-a65704e79acb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1ztgA0bReGx66d8Lnb55Uc24cw0cKOku8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/53b769a9-c8e0-445f-b8b0-83a3517b5fbd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e485f904-98d1-4490-a8df-ca2e2ce2bcbd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'الخامسه', 'link', '', 'external', 'https://drive.google.com/file/d/1d3uyPHjMZHWiO8J5L2hfxvb__1ju4wiN/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'الخامسه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/d76b586c-f9ab-4477-8a09-777c180289c0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1HFzb9ARlRVm0zUJL3Pap2TIDZmSvDBtG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-200' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-201: اصول الاقتصاد (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'اصول الاقتصاد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-201'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/c3a1e20d-bcb7-402b-9fa2-f2976a4ad3fe', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fb1e160f-eea8-4dd0-8685-7640d41e7554', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1q8SueYQpDb8J8lDjoCB3znUgecR3mb7O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3518bd35-778b-4a9a-8e43-e099f865c0a2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1NqrYODhAP-XgLzpNlVIkz7dS8MQoRFIP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/342bea84-3b14-4da3-bb6a-533e9c73974a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1YPsJuxwagklqbwvLBSvqeR9lRW1kK_5o/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/2a46080d-b7b7-4c97-b70a-3da156530607', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-201' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-202: اصول الاداره (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'اصول الاداره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-202'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/f13076f7-138b-4d92-848d-3602d56b0243', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LCPCa3JDr2PnGtUBnyDJDC12qfr3sKQO/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/797f831a-2fe0-4ba3-b32a-cd0d2efee6de', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/0afeaeb4-da66-49e6-88fa-b889a7134201', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1lTFdGmR4VrZOGN2-aukRMqKQr_4WQ8DQ/view?usp=drive_link', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/d851cadc-0c6a-4dcc-a776-5439232ae9e2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/1c863778-97d2-431a-8082-0de978fbbd14', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1AGI1NlvFeQbkp2zHX2Yc6x7LOL-0WAQp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0f7c85a4-6996-4640-860c-9a77de844d6f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bd2ef0e5-1421-4920-80c5-234cc22b888d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1r2EHIZ9ZmIcV1sl_9zQ6KcPYqBrju4F7/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثامنه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b68d0fc7-46b1-49e9-a2a9-fd350dd1b783', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1k29PKU-LP8mRpzvdSKigjVRWiiyHiOP9/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره التاسعه', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5a662813-e005-43bb-b414-12ce5971ef98', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1r3qQUBYuwdbeZD9zrsWvGwOgY24mVstt/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-202' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-203: مبادئ القانون (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مبادئ القانون', NULL, 0, now()
FROM courses c WHERE c.slug='sky-203'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/c2222909-26dd-4ff4-b73f-4329a70ff53a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1bSvGLwoDXVD2yqMw1LRgBQjIDp-a-rjJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/af26416a-b047-4695-9942-292cd14aef9f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1hZxFkgsh-tTaxypryl_1Z2fPo2b0cf22/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cda671dc-9741-42e2-9b56-7797cd6e7188', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/e9ab4715-7a1d-4150-b756-c80d566341a1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1OnylRZl9XiIzLfLqYiYqFudMw0Pij1WL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-203' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-204: مبادئ علم السياسة (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مبادئ علم السياسة', NULL, 0, now()
FROM courses c WHERE c.slug='sky-204'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى انتساب فقط', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/f24f0788-a1f9-4258-8d52-c31b9f8fce91', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1-wlRbuVDYdIX_ax3920RQPNT3GkRrjQa/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه انتساب فقط', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9ca8fa22-d81c-497c-a599-568e7b78ac8a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'الرابعه', 'link', '', 'external', 'https://drive.google.com/file/d/1-tXXCnGxFKJsixCc9LhMMuUpqewdtjnv/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'الرابعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه انتساب فقط', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a751559b-b707-47b0-965d-9c2805856817', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1UGPRa8LVtfw1oVfwliBV3aqi02ZPq3db/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1-wlRbuVDYdIX_ax3920RQPNT3GkRrjQa/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي انتظام', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/f732df9d-d38f-4aa4-b0b8-fe9bea8481ac', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/15AJyvyyqfLXg-kZr0xzsDI_DgSlOfiXz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-204' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-205: دراسات تجاريه باللغه الانجليزيه (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'دراسات تجاريه باللغه الانجليزيه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-205'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/066fa14b-fa31-4f4a-be03-a75b6f0adad5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه 1', 'link', '', 'external', 'https://drive.google.com/file/d/10bA3jVYSSC4j1Up5yB4vKHAHnkaILMHp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه 1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/fb5fbdc0-f476-4ec1-8663-d9b6f4d94ee3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه2', 'link', '', 'external', 'https://drive.google.com/file/d/1Iigx0irMHvX78-baRzGKr669uM9B_hPW/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/e278786c-b976-4c15-ae02-2201782a5d11', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه 3', 'link', '', 'external', 'https://drive.google.com/file/d/1hCp7BnOVae01xi6DTOFTCLhw2dZ_ZQuV/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه 3');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/115424f7-1f1c-4fca-beab-875db4c44441', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/4f06d802-09dc-4813-8293-5aa0c2e1a897', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1QgdmqUL1Vm0qMTcT0Kw8vwjI9qvf4bC2/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'بنك الاسئله', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1Kw617Gznp0NTII7p2CTC_PMUsl9t_u4R/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السابعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/9473615f-dad8-4931-9fb5-8819537580c9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1wF2PKh_a9nwHvbzNYPabiC_V5OuCIcPI/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-205' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-206: باقة ميدتيرم محاسبه ماليه (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم محاسبه ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-206'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( تعريف المحاسبه - معادله المركز المالي )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/00f93043-e99f-45ac-8d5d-5abf0f08d9b5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1CO1XP-0jZRPZcH985RT2EdZAgmt_CfD3/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'العمليات الماليه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/edd0eab1-3528-47ac-9631-eda942925375', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'قيود يوميه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/36c4dbd3-32a8-466f-b8da-94978bbcf228', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'دفتر الاستاذ وميزان المراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/967233d6-b91d-4a77-b93a-c47121768409', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث ( عمليات رأس المال )', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/096ef1a3-0b31-404f-bc2d-a6aa622381dd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس البضاعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/dad64fe8-f3c1-49d5-b7e7-7336927bce04', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/47e9eafe-271e-4980-950a-1fe034075db5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-206' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);

-- ===== sky-207: باقة ميدتيرم مبادئ الاقتصاد (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم مبادئ الاقتصاد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-207'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول ( مفاهيم وادوات علم الاقتصاد )', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/30cb6a71-0b65-406b-baaa-6bba8784761c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج 1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج 1', 'link', '', 'external', 'https://drive.google.com/file/d/1scWWVXX7mRK-P9FfTqUUTTAVxmrRlAVJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج 1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مفاهيم اوادوات التحليل الاقتصادي', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/7380d2a8-4ec0-46fb-b3dc-8f57e1483d53', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/6b4309e7-c048-4093-8a55-ea25e73ef7e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/8b7f8d1c-35e0-4ecb-a888-c33bc91b7cab', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bbd6ad18-fa33-49a3-985a-ded7f1589c19', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'بنك الاسئله المتوقعه', NULL, 6, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'بنك', 'link', '', 'external', 'https://drive.google.com/file/d/1ol4FSXj57BeHEhS5BWaLZAzznKQ_4IX8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-207' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'بنك');

-- ===== sky-208: باقة ميدتيرم سيكولوجية الابداع (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم سيكولوجية الابداع', NULL, 0, now()
FROM courses c WHERE c.slug='sky-208'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الاول الذكاء الانساني بين الاتباع والابداع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/1726bb16-9539-475f-9adb-c2756afad9ed', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/15C3yG8X3_Z3Tl2QKyH8bqz59eHa5hbMF/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/590dab7f-33b0-4c21-99bd-20aef8441cdc', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cd4abdcb-edd6-4b63-899b-c39232ac9da0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/86679ac1-92f6-4628-b428-77995a095cb3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1ecc03ba-d968-4383-85da-25429fe11d42', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1LEA4lKSoDU0h-ATEbg6HXViF9-6snox7/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-208' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-209: باقة ميدتيرم سلوك تنظيمي (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم سلوك تنظيمي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-209'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f3b65a0a-33e6-40b2-96e5-348ed7fb97bd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1dLfTSbpWCdGeYuqXrlAfAioVnFAvbaid/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/a797d399-4617-43f6-8a1f-c1992cff98e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/abd00e3f-ffa0-42d6-951b-0c0746446bcb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/e75e698f-a961-4a28-9a51-3be494613cfb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/643c80e2-f906-4dec-92e4-56b1561cae4f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-209' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-210: باقة الميدتيرم مقدمه في الاداره (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم مقدمه في الاداره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-210'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5c871842-457f-4930-a3e4-27583dee4a4b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1psxQyH5fH1CPVAr2fHr0MYHM36COyA_l/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c4a08399-c5ce-4fdc-ad21-771fd3ba69e2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/12d331fa-4ad5-4c2a-ba16-35919f4e5766', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/652c7c75-0b83-466d-86dd-cec3af39c604', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه.ج1', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9cf5f007-edbe-47fa-9561-c2fa6aa66ad7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/16dWl_w1JQZ5O0Oq5ypWs0nC9wnZH20yQ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/1539f715-3549-44cd-a1ef-847ab5de6a23', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/14z9LMdm8cwHV5eF6LrmHZMLgNfuCLVQG/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-210' AND ch."order" = 0 AND l."order" = 6
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-211: باقة الميدتيرم تكاليف (9 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم تكاليف', NULL, 0, now()
FROM courses c WHERE c.slug='sky-211'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3c705ac4-8521-40fd-9e2a-18a84fe45de7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1uJ0AC40FtHrK6URPa36RKnpnPkNEmge8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/4730aacf-aae3-4871-aef9-ee2dc7b01ceb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0ed16b34-23f8-439d-9f83-26c9868b929a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/7a08c93e-5fa2-41a3-b1b8-2919dc5d883e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/de5eee25-47b3-40b2-a31f-4d43361bf17d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'النظري', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f7a875c2-6d95-47fe-b618-5551c6d4441e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/dbb96681-b0df-4fd0-842f-c2c53a1202de', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعة ج2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8fba68ab-4038-4b4e-8024-48a4f63f4ab7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-211' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);

-- ===== sky-212: باقة ميدتيرم رياضه (11 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم رياضه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-212'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f7a09ae-8e23-4bf8-a642-ad04d35f8aaf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/43fc020b-c4cd-4d08-adbb-78d26350292b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1th-ePith5CFcm_6xcPCENKkyMrRs25wb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/da8cc21f-30f4-42fd-b1e3-02e4432c6020', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/13f81409-bdba-47a7-8d6e-c9a2037e5a95', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c5a0e7f9-b384-4407-b094-6100b24ffe18', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/bb411e0c-9177-4017-8e95-0bb66b6c1a47', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/159c476f-c7cd-4891-8e5f-2f30af1ff6e0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/051b7637-8b8e-495d-9e63-4b772f99d9e4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1T8zBnWk_GW9qCMNNIfMOBsGQYMWj6ZYp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة مراجعة طلاب الدمج', NULL, 10, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 10);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة الدمج', 'link', '', 'external', 'https://drive.google.com/file/d/1T8zBnWk_GW9qCMNNIfMOBsGQYMWj6ZYp/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-212' AND ch."order" = 0 AND l."order" = 10
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة الدمج');

-- ===== sky-213: باقة ميدتيرم تسويق (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم تسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-213'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fd5726ef-df85-4bfc-9e83-a36e749a2ce2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المحاضره الاولى', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/105r_SRhT61G7rwxQFpQ4wizL7Vgl-iG1/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcb13418-a6c9-4a32-b5b8-daccbbd45c9d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1b2CY1PY29EQBkYoMZHu68oPi32RYPi2N/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/deaa3e61-df50-4a0e-b4ab-1983879c6034', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/008d2e4e-1889-4089-8e8a-1e0226b89732', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/325b6c42-30a0-48cf-9310-e8a12d7a33c1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-213' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-214: باقة ميدتيرم صحه عامه (10 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم صحه عامه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-214'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/29b019fa-1c54-4331-8daf-ceec51bf3774', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1hrY0RVVDPl-KfnLVLLG_s-GgxUDy2LNU/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27c46354-a108-4ec0-8983-4dac31ae739f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/e5460f69-2e4d-4a8e-9253-9de3fd86095b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/78cb3e1a-f18c-410b-b106-e7451e8bbd37', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/f6b83676-9d49-49a9-b546-671f6b54921a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bd5d738c-38b9-4a52-a000-3ecfee23c30d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/66cbb2c0-2e16-4c01-aeda-a9e05e0c9fef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/22cdd3a5-d4ee-4594-9257-41376e58130d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 9, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المراجعه', 'link', '', 'external', 'https://drive.google.com/file/d/1iZvqJotQuEBW5sAHRy0HPoteUEBv1h3f/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-214' AND ch."order" = 0 AND l."order" = 9
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المراجعه');

-- ===== sky-215: باقة ميدتيرم تكنولوجيا (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم تكنولوجيا', NULL, 0, now()
FROM courses c WHERE c.slug='sky-215'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/0484b58e-4268-46de-9514-938eb6f8bbf9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1QNCr5lUJBGLiC0uVGxGTc8CeQXSWALMc/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/f05fa299-b68b-4f97-bebe-18f3c25cb4d8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://vz-190e0eb4-2ce.b-cdn.net/24285e20-e6ac-46aa-ab52-4b4dd259a089/playlist.m3u8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/3efd92a3-ef26-4a39-808d-844bccbc54d0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة', 'link', '', 'external', 'https://drive.google.com/file/d/1Rdq9_yTpD0Q74EjsHBLumhJ4ToiI6vmM/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-215' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة');

-- ===== sky-216: باقة ميدتيرم محاسبه حكوميه (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم محاسبه حكوميه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-216'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/73f2182a-dcdb-4692-9ecd-c1a294b99d68', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1GzLZ9cd8h2C0oOKGd7kDYejn0y-xWHZ4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/91e5f0d4-b915-47be-af22-edcb1569338f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/82225ac9-f97c-4c32-862c-22efba9befb3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6ce07534-3aa4-49c0-8996-76a94adff6fe', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/86f32e83-7347-4711-b1a8-cc2ad6eb9b6b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6669f745-0180-4bdb-972d-a21a3dd597e1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9e95a19c-5bcc-46af-8545-8d41cad93e05', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-216' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);

-- ===== sky-217: باقة ميدتيرم احصاء (10 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم احصاء', NULL, 0, now()
FROM courses c WHERE c.slug='sky-217'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b0ef2cc8-f4eb-4a5d-8e12-fba5623ba43e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1Z-mKB4nMKaizQrG4MVm03JNfrg6MmaWk/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a80f9c50-21fa-4086-ad3f-9ad162d447e0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/db1e0028-045b-4a44-85a1-1aae69e78c23', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bd87c62e-a712-4e06-898e-6a4ff9a851ef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e03bfe03-e8e1-4fa3-a0e8-c679207dcfbb', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c417322b-4f78-4cf7-aa7d-262e21a5214e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/5e164894-51b7-42b7-914a-00d046d81d61', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 8, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المراجعه', 'link', '', 'external', 'https://drive.google.com/file/d/1S3dmthV6gl1lVdosrCymHnGwPrVxTH-O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0 AND l."order" = 8
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المراجعه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/2eaf7211-4012-409d-9997-aa51b768acfd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-217' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);

-- ===== sky-218: باقة الميدتيرم ماليه عامه (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم ماليه عامه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-218'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/7551073b-72ea-4413-9aa5-35fc399ae2e7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1QXi-cwnqWFR76XoDdmT1g8idN9u3TQ4O/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/cb39854b-2b54-40d2-bebe-73d133d80f5e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/54212a86-a66b-4e93-8c8d-26448efc7780', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1xFCwIBjn3eJs3UakcrJ-1vKsPsjtzRpD/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/ffbead5a-fc28-403a-8041-7f3456802786', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة المراجعه', NULL, 5, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمة المراجعه', 'link', '', 'external', 'https://drive.google.com/file/d/1k_Y5pnZbracfBzHRwLqa8CDIxml5M5bw/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-218' AND ch."order" = 0 AND l."order" = 5
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمة المراجعه');

-- ===== sky-219: باقة الميدتيرم تامينات (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم تامينات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-219'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/766212e0-132a-4dbe-a073-06e34e53cd66', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1iTTzN5XMD0j1v10oiqapIGlUw_fHFTx8/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/914c71af-d740-4e82-a47e-1134d74857d2', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bf330304-49ef-4bc5-8065-e80f051a34be', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c4b4e0ee-645d-4c98-b22c-e38d44ae9a02', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/2fe1e384-0a7d-4f92-b5fa-511a959b063b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره السادسه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/7c80d95a-9436-4553-b766-875872aa3ace', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/dcd91882-5553-423b-87b0-f436656d9085', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1vx4TqVdSkEqn1IR20XZM7w0tu43npjVZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-219' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-220: باقة الميدتيرم ريادة الأعمال (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم ريادة الأعمال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-220'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/322d0b06-63f2-45b5-81fd-f66edef590a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-220' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-220' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/12DcXf_lLt9CQnpKoCOyg2peOJGk0xQNB/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-220' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/71276e1b-402c-44c7-9545-d67eabb1e235', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-220' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/baf60c82-b0c8-47d4-8ad2-fb1301ff6cc1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-220' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/9c668cc4-d939-4813-8549-4c5a17fc09e9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-220' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-221: باقة ميدتيرم محاسبه اداريه (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم محاسبه اداريه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-221'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3b74deab-64b7-4da5-9636-b71af8ce8218', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1uX7u3TvwEIE2WCV_sblhXVWvTUpIWlS0/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e266ad80-3e4a-4572-8f07-9b9eaed89514', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8c9fe4c9-7c9b-4c39-beca-cc9606a215a1', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/521e08ac-9011-44ad-8bc0-9902a4415020', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f0c27d8c-558f-4905-b682-c856568eacef', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/70a6bf84-fbf1-4bed-bf1a-587bc78afea8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-221' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-222: باقة الميدتيرم دراسة جدوي (8 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم دراسة جدوي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-222'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/e9d5d826-323b-4d00-9bd0-0e9c3dadda59', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1RiNiv2jFScBI2lc5hP4tGeUfGDHjMsaJ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/d1944f10-aa73-49e4-a2f6-28dccf2d6337', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3972f41c-380c-476d-9b0d-0192d5339bfa', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/90fc043e-14ee-4094-8ba1-d44da1067799', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/bf40215b-a637-4df0-9a16-a66b11647860', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/c252adee-48d3-4d86-bfb0-41207d8c4730', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'امتحانات ميد تيرم', NULL, 7, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'امتحانات', 'link', '', 'external', 'https://drive.google.com/file/d/1ptsrgaN6ueIMnj84RXwmCmLTQG3LKy-A/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-222' AND ch."order" = 0 AND l."order" = 7
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'امتحانات');

-- ===== sky-223: باقة الميدتيرم تقارير ماليه (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم تقارير ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-223'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/e1d9702c-4f5f-41ca-b921-056afc681fb0', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8d1abe7a-e808-4821-b0ea-c32b8ef0d339', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/49a53623-5642-4606-8415-e0f7ce77402d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/13bNyddpucrU6JHwtezGniO6WSF88BM5V/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9b2c186c-7c7c-44ae-86ec-3f966dd28e52', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/9d595388-293f-47d8-840e-b36c3eee9ac5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-223' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-224: باقة الميدتيرم حوكمه (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم حوكمه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-224'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/0bdfdda9-302a-413c-aeeb-307d23a88f9c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-224' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-224' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1AI54zS9sgVY_t8E5vjovguEZ3EqVky7q/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-224' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/750e4882-945c-479e-ab9d-a673165082ae', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-224' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/d94e53c5-0790-4f95-ab92-db14e337e2dd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-224' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/8a35effc-2d6d-4169-ace9-0f01fbc8322a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-224' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-225: باقة ميدتيرم مؤسسات ماليه (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم مؤسسات ماليه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-225'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f5ae747-474e-4df7-b004-78df0074671f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1gzs4B0FHKaFSRYGGwwvRlEYFeW84reo0/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c6cf420c-818d-4759-9c10-36822fd41dce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5a0edf60-4b6d-4d96-8b75-919120b753e9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/0d26614e-700b-4312-a702-31096ad0d1af', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الخامسه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/f67b9102-20ce-4250-95b9-638f7194272a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/050c6364-a82e-41d6-8225-ccab18cd7e95', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-225' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-226: باقة الميدتيرم تمويل شركات (7 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم تمويل شركات', NULL, 0, now()
FROM courses c WHERE c.slug='sky-226'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4aa1dea-2729-446e-af4f-a449c8188ebc', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1iWa-UIx5PFcMloJGh7nBhBnyfPOehOY9/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d9383d4b-98de-4124-afe9-41a43e10bb79', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/722a7256-4434-4a8d-ad0b-f26da95c46d9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1K0AAaPbg_1zO-GRzcUuxcH-PkmPfCBMt/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمة الفصل الرابع', NULL, 4, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1sZ4bRAaUmXYRQ8kcaR18QMA-BseAW67H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0 AND l."order" = 4
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/54c525d0-da0e-454b-bbe1-b0fe23317336', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/974f1625-52be-4750-a36f-68e73896421f', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-226' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);

-- ===== sky-227: باقة ميدتيرم ادارة الانتاج (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم ادارة الانتاج', NULL, 0, now()
FROM courses c WHERE c.slug='sky-227'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/37ef8f5a-4330-436c-93d9-9806c3553f4c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-227' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-227' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1_GssYB8oCnFIgYgQfswH-1GUJlXugu6t/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-227' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/72834c44-95d1-4e94-b741-76988c16b65b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-227' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/f3e4945a-c1bb-42c1-aa90-2252a5924df4', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-227' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/645cd962-7b46-4659-8c70-c7cc9c02ea28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-227' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-228: باقة الميدتيرم ادارة سلسله توريد (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم ادارة سلسله توريد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-228'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/587a2244-8b75-4870-b91a-a32fe9610800', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب', 'link', '', 'external', 'https://drive.google.com/file/d/1jwwpk4w3_o9EVBPM20FlA46vonT2zAq6/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/48a1d013-e574-4e61-b58f-d5abe95ef27a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/a66c5681-06db-41f3-80d8-05e4532d4525', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/e1e3efc2-51ed-4487-b87b-34eb97c78b14', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/6d2a9084-1ef2-41a5-a5d1-14dea8122644', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-228' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-229: باقة الميدتيرم ادارة اعمال صغيره (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم ادارة اعمال صغيره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-229'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/32b9b10a-19af-4235-9c2c-6cf89b6d3e78', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-229' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/70f6616f-7a02-4d6d-b01d-3afad4e5c396', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-229' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c1598b66-30eb-491f-b419-f67bc9e0fa1d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-229' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/fb3283bf-c543-4591-9619-4dfb0f72eb32', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-229' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 4, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-229' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b5bee572-5563-4012-8e13-c998f109ad7a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-229' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-230: باقة ميدتيرم اتصالات تسويقيه (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم اتصالات تسويقيه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-230'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/c3a574c1-33f4-4e76-8483-d931a119d352', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-230' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-230' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1ptSpJ3xUuSCPrY5MfMBvaLmBYmlzIO9P/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-230' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/46147d05-8dd8-4a06-b2a8-e0202077b82d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-230' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه شامله', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/ab145473-38d4-4f75-9706-5038b366d66d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-230' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-231: باقة الميدتيرم بحوث تسويق (0 lectures) =====
-- NOTE sky-231: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة الميدتيرم بحوث تسويق', NULL, 0, now()
FROM courses c WHERE c.slug='sky-231'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-232: باقة ميدتيرم سلوك المشتري (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة ميدتيرم سلوك المشتري', NULL, 0, now()
FROM courses c WHERE c.slug='sky-232'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج1', 'link', '', 'external', 'https://drive.google.com/file/d/1dLfTSbpWCdGeYuqXrlAfAioVnFAvbaid/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج1');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/692bd4a4-1be6-4cb9-bf24-2e31f0b83344', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى', NULL, 6, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/b2afacb1-bfd7-4f9e-a087-69b4c760c270', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 6);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 7, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/167d864b-d8cc-4e86-bf3c-252b889ab9c3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 7);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 8, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/14c5ccfa-8990-433e-9b1d-1dfde7799cba', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 8);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الرابعه', NULL, 9, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/572480d2-3677-461d-bc62-43bf8ee39973', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-232' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 9);

-- ===== sky-234: باقة محاسبه ماليه انتظام فاينال (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'باقة محاسبه ماليه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-234'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/76c85056-d468-48b3-8f66-798e9399d52a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-234' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-234' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/14qT257_ex2bMcPZW1erVrYoH7chevvoC/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-234' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج2', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0934dd4-421c-4229-8038-3dd784b82f07', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-234' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج3', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f0f3761-03d5-48ad-bfb2-1a172af31caf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-234' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج1', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/ce64973e-b6ba-40cf-a3f2-cf111c119b38', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-234' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-235: مبادئ الاقتصاد انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مبادئ الاقتصاد انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-235'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-235' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1UTrFmW0DFn_JFXVoo83VbFf_18SuSDnn/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-235' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/6a84c84b-24dc-4c2b-b816-01119cab98fd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-235' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a181f32c-ee8e-406a-ac46-6e53b52cefda', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-235' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/925606bc-3361-4b37-bc8b-f24f4c10aa0c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-235' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-236: سلوك تنظيمي انتظام فاينال (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'سلوك تنظيمي انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-236'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/585f5c7e-8a5b-44a8-a71b-a36fbbfc2545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-236' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-236' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1pNaLDP6jZ_zzF6yWFrnTorcF2Ij882hL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-236' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/63b2b7df-ce36-4012-b97f-a04622399946', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-236' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-237: سيكولوجية الابداع انتظام فاينال (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'سيكولوجية الابداع انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-237'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9fc94045-a0bd-4a45-95a5-190f0802e7ce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-237' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-237' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H_fGcJAEPWsxGzDzkNxZnIUrBfOibUNA/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-237' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-238: مقدمه في الاداره انتظام فاينال (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مقدمه في الاداره انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-238'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/72ee8acf-0b46-455f-960c-2d5dc7208f9a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-238' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9a6dc283-650a-4074-91b2-74b836bb86e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-238' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-238' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/16JrZ4VjAwNOhOmIG-qtwGLC0qspGSJXP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-238' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a5ac28df-3726-4f47-a05d-285b543c3bb9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-238' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c96b53ae-d185-41e1-a0e9-b0432921615b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-238' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-239: محاسبه ماليه انتظام (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبه ماليه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-239'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/76c85056-d468-48b3-8f66-798e9399d52a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-239' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-239' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/14qT257_ex2bMcPZW1erVrYoH7chevvoC/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-239' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج2', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0934dd4-421c-4229-8038-3dd784b82f07', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-239' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج3', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/6f0f3761-03d5-48ad-bfb2-1a172af31caf', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-239' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع ج1', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/ce64973e-b6ba-40cf-a3f2-cf111c119b38', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-239' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-240: مبادئ الاقتصاد انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مبادئ الاقتصاد انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-240'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-240' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1UTrFmW0DFn_JFXVoo83VbFf_18SuSDnn/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-240' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/6a84c84b-24dc-4c2b-b816-01119cab98fd', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-240' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه بعد الميد', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a181f32c-ee8e-406a-ac46-6e53b52cefda', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-240' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/925606bc-3361-4b37-bc8b-f24f4c10aa0c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-240' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-241: السلوك التنظيمي انتظام (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'السلوك التنظيمي انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-241'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/585f5c7e-8a5b-44a8-a71b-a36fbbfc2545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-241' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-241' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1pNaLDP6jZ_zzF6yWFrnTorcF2Ij882hL/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-241' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/63b2b7df-ce36-4012-b97f-a04622399946', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-241' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-242: سيكولوجية الابداع انتظام (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'سيكولوجية الابداع انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-242'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/9fc94045-a0bd-4a45-95a5-190f0802e7ce', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-242' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-242' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H_fGcJAEPWsxGzDzkNxZnIUrBfOibUNA/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-242' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-243: مقدمه في الاداره انتظام (5 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مقدمه في الاداره انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-243'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/72ee8acf-0b46-455f-960c-2d5dc7208f9a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-243' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/9a6dc283-650a-4074-91b2-74b836bb86e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-243' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-243' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/16JrZ4VjAwNOhOmIG-qtwGLC0qspGSJXP/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-243' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/a5ac28df-3726-4f47-a05d-285b543c3bb9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-243' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c96b53ae-d185-41e1-a0e9-b0432921615b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-243' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);

-- ===== sky-244: محاسبة التكاليف انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبة التكاليف انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-244'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/65e73181-2295-4aaf-87dc-d939e0923122', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-244' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'صرف المواد', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8710cf45-f8f0-42aa-be28-37f185eccc12', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-244' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-244' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1O7cknJH0uE7_4ggw6QyyrA4nRjlw_j-H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-244' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0645e20-1878-410d-a5bf-08132cb3c1a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-244' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-245: رياضة الاستثمار انتظام فاينال (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'رياضة الاستثمار انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-245'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج١', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a45a4c5e-9290-4acc-a64f-5a5d0865d9f7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه 1', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b60578c6-1b84-4dd6-8923-a80bae66be0b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'القيمه الحاليه والخصم ( الفائده المركبه )', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/366064c7-01ed-4b88-bad6-37a62ddb412e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1koUQ3BcOQf5kv2T4o-iqKn-mr45UKR6k/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس القروض ج2 ( الفائده البسيطه )', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/76657532-f72b-4290-9a0b-237b25b0ff36', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه ( تسوية الديون)', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/62993afa-2002-4d84-a4b9-4c52a650a205', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-245' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-246: تكنولوجيا المعلومات انتظام فاينال (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تكنولوجيا المعلومات انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-246'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/33513959-10bd-432a-9bca-5a6b41adf193', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-246' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-246' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/13S8E627kD5EOmLXw63WMwP4f_vF-f0Oe/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-246' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-247: اصول التسويق انتظام فاينال (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'اصول التسويق انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-247'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/77330010-61bd-47ea-b207-2522ed923993', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الرابع', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00c1844d-56b8-4165-a30e-c555c67b29f5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1SInITTfMTwFnwUlnjnIqYINu-YknpZMY/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00a0b137-bf66-41b6-9707-10ee0ff128c7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/62534000-7fa0-4dca-b706-e45927f1388e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcc1b692-7347-4a67-9048-129bd8891c49', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-247' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-248: صحه عامه انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'صحه عامه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-248'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-248' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1ln-xcwqa1Wj7yQox7PYOG2VO_954mEyf/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-248' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/393fd047-d162-4d86-9fc9-ebd895ea6577', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-248' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5da7bd46-5610-4e4e-9098-33ebb00e52e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-248' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27782155-0e7a-4a9e-825f-4556f97c18ad', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-248' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-249: محاسبة التكاليف انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبة التكاليف انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-249'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولى بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/65e73181-2295-4aaf-87dc-d939e0923122', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-249' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-249' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1O7cknJH0uE7_4ggw6QyyrA4nRjlw_j-H/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-249' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'صرف المواد', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8710cf45-f8f0-42aa-be28-37f185eccc12', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-249' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/c0645e20-1878-410d-a5bf-08132cb3c1a5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-249' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-250: رياضة الاستثمار انتظام (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'رياضة الاستثمار انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-250'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس القروض ج1', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a45a4c5e-9290-4acc-a64f-5a5d0865d9f7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/b60578c6-1b84-4dd6-8923-a80bae66be0b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'القيمه الحاليه والخصم ( الفائده المركبه )', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/366064c7-01ed-4b88-bad6-37a62ddb412e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1koUQ3BcOQf5kv2T4o-iqKn-mr45UKR6k/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس القروض ج2 ( الفائده البسيطه )', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/76657532-f72b-4290-9a0b-237b25b0ff36', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفائده المركبه ( تسوية الديون)', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/62993afa-2002-4d84-a4b9-4c52a650a205', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-250' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-251: تكنولوجيا المعلومات انتظام (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تكنولوجيا المعلومات انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-251'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-251' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/13S8E627kD5EOmLXw63WMwP4f_vF-f0Oe/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-251' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الثالث', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/33513959-10bd-432a-9bca-5a6b41adf193', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-251' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);

-- ===== sky-252: اصول التسويق انتظام (6 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'اصول التسويق انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-252'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/77330010-61bd-47ea-b207-2522ed923993', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الرابع', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00c1844d-56b8-4165-a30e-c555c67b29f5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1SInITTfMTwFnwUlnjnIqYINu-YknpZMY/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/00a0b137-bf66-41b6-9707-10ee0ff128c7', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 4, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/62534000-7fa0-4dca-b706-e45927f1388e', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 4);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 5, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bcc1b692-7347-4a67-9048-129bd8891c49', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-252' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 5);

-- ===== sky-253: صحه عامه انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'صحه عامه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-253'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-253' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1ln-xcwqa1Wj7yQox7PYOG2VO_954mEyf/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-253' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/393fd047-d162-4d86-9fc9-ebd895ea6577', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-253' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/5da7bd46-5610-4e4e-9098-33ebb00e52e5', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-253' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/27782155-0e7a-4a9e-825f-4556f97c18ad', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-253' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-254: محاسبه حكوميه انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبه حكوميه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-254'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/800a1ec8-6a76-4d09-a6d9-a3332dd0f545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-254' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-254' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H2JZXjsoTHEFkVx_GNDZcz6W0VgQSo10/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-254' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8b883495-aef8-42ef-a667-80d63f7250e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-254' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3e6ffedd-3a18-4c29-bd78-6eafa67c66f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-254' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-255: احصاء انتظام فاينال (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'احصاء انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-255'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'توزيع بواسون', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/afab9599-5d3f-4049-bc3c-b3426a541a75', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-255' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-255' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/10TaC5SIS_aFAmjHOM65PJG09GUrXK9EK/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-255' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-256: تامينات انتظام فاينال (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تامينات انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-256'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-256' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qWJxz2K0d5nkP1hcdozXibpuO5MHXzk4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-256' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع والثامن', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f3c18ae-2629-4b57-90d9-e524d78e7b62', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-256' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل التاسع', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a6db3be0-535f-4a61-92b0-119a11786e90', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-256' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-257: ماليه عامه انتظام فاينال (1 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'ماليه عامه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-257'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bf705001-38be-4f98-ba44-d52aa0be80c9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-257' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);

-- ===== sky-258: ريادة الاعمال انتظام فاينال (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'ريادة الاعمال انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-258'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-258' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1u9OFMHSBrkBOsjmWG2N0d3IAkhfDAheg/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-258' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-258' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);

-- ===== sky-259: محاسبه حكوميه انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبه حكوميه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-259'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/800a1ec8-6a76-4d09-a6d9-a3332dd0f545', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-259' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-259' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1H2JZXjsoTHEFkVx_GNDZcz6W0VgQSo10/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-259' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/8b883495-aef8-42ef-a667-80d63f7250e3', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-259' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثالثه بعد الميد', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3e6ffedd-3a18-4c29-bd78-6eafa67c66f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-259' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-260: احصاء انتظام (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'احصاء انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-260'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'توزيع بواسون', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/afab9599-5d3f-4049-bc3c-b3426a541a75', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-260' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-260' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/10TaC5SIS_aFAmjHOM65PJG09GUrXK9EK/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-260' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-261: تامينات انتظام (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تامينات انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-261'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 0, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-261' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qWJxz2K0d5nkP1hcdozXibpuO5MHXzk4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-261' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qWJxz2K0d5nkP1hcdozXibpuO5MHXzk4/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-261' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع والثامن', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/3f3c18ae-2629-4b57-90d9-e524d78e7b62', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-261' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل التاسع', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/a6db3be0-535f-4a61-92b0-119a11786e90', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-261' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-262: ماليه عامه انتظام (1 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'ماليه عامه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-262'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/bf705001-38be-4f98-ba44-d52aa0be80c9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-262' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);

-- ===== sky-263: ريادة الأعمال انتظام (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'ريادة الأعمال انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-263'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الرابع', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/0005b58a-0a1c-42aa-9d2c-845023dd2a0a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-263' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-263' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1u9OFMHSBrkBOsjmWG2N0d3IAkhfDAheg/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-263' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-264: محاسبه اداريه انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبه اداريه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-264'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4885346-2beb-49f0-9cc1-b5d3f14c1ed6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-264' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d8afdf1d-be56-4919-9d53-520816211876', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-264' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-264' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1GqcNd9DvllV1I9Pn1k80UaxMtBnprvqZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-264' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5feddc79-7f09-4119-8b11-6639d67102c6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-264' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-266: تقارير ماليه انتظام فاينال (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تقارير ماليه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-266'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/cf56c2fb-cab6-47bf-9305-f2437503b474', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-266' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-266' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qrMOoVmGN6emDgoAzO6DrCT-zoMUgRN_/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-266' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/20e420f3-d9c1-4596-ab4b-8984f5afa70d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-266' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-267: حوكمة انتظام فاينال (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'حوكمة انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-267'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/2a16a99c-40d1-4f08-bb98-2901cb0d5365', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-267' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1YY1hCKkIKdwNo3hsaInUYUWgIz7MJO5u/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-267' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 1, 0, false, NULL, 'bunny', 'https://vz-bc8359a6-05b.b-cdn.net/c709f24c-002f-446c-a213-ed8c715df2f9/playlist.m3u8', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-267' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);

-- ===== sky-268: تمويل شركات انتظام فاينال (1 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تمويل شركات انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-268'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3a8286ae-4880-430b-a569-b8848d5164ea', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-268' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/11LVSQDxOFx4RDgSO894Gsm1mrIDrsco7/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-268' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-269: مؤسسات ماليه انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مؤسسات ماليه انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-269'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5da88543-f514-4268-97de-8f3c2852d026', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-269' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-269' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/19x4Qh6T7eKkttjh5DmKuJ3VLOkC6zFJz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-269' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4de1d89-b4e0-4776-96f5-cae1328a21ca', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-269' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1015e6c3-3047-4b2d-81fb-7b9e7be41102', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-269' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-270: ادارة الانتاج انتظام فاينال (0 lectures) =====
-- NOTE sky-270: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'ادارة الانتاج انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-270'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-271: ادارة توريدا انتظام فاينال (0 lectures) =====
-- NOTE sky-271: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'ادارة توريدا انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-271'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-272: اعمال صغيره انتظام فاينال (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'اعمال صغيره انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-272'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج2', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5a200576-819d-4263-aeea-4ae28ff6c716', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-272' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس ج1', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-272' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);

-- ===== sky-273: دراسة جدوي انتظام فاينال (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'دراسة جدوي انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-273'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة السيوله', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cfcb95c1-4d98-4c1f-a248-03914e91812a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-273' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1I8wTc_hIBs_HjUP3jP3A_Phb2BWEUxLb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-273' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/27098994-b1b4-40f5-ac70-9c032449b346', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-273' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/faab18d6-63cc-4323-8340-e36059c02424', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-273' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-273' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1I8wTc_hIBs_HjUP3jP3A_Phb2BWEUxLb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-273' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');

-- ===== sky-274: محاسبه اداريه انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'محاسبه اداريه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-274'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4885346-2beb-49f0-9cc1-b5d3f14c1ed6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-274' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d8afdf1d-be56-4919-9d53-520816211876', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-274' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-274' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1GqcNd9DvllV1I9Pn1k80UaxMtBnprvqZ/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-274' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاخيره', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5feddc79-7f09-4119-8b11-6639d67102c6', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-274' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-275: دراسة جدوي انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'دراسة جدوي انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-275'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'موازنة السيوله', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763352/cfcb95c1-4d98-4c1f-a248-03914e91812a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-275' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1I8wTc_hIBs_HjUP3jP3A_Phb2BWEUxLb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-275' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/27098994-b1b4-40f5-ac70-9c032449b346', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-275' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'تابع الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/767547/faab18d6-63cc-4323-8340-e36059c02424', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-275' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 3, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-275' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1I8wTc_hIBs_HjUP3jP3A_Phb2BWEUxLb/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-275' AND ch."order" = 0 AND l."order" = 3
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ج2');

-- ===== sky-276: حوكمة انتظام (2 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'حوكمة انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-276'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/2a16a99c-40d1-4f08-bb98-2901cb0d5365', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-276' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1YY1hCKkIKdwNo3hsaInUYUWgIz7MJO5u/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-276' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/c709f24c-002f-446c-a213-ed8c715df2f9', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-276' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);

-- ===== sky-277: تقارير ماليه انتظام (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تقارير ماليه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-277'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/cf56c2fb-cab6-47bf-9305-f2437503b474', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-277' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-277' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/1qrMOoVmGN6emDgoAzO6DrCT-zoMUgRN_/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-277' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/20e420f3-d9c1-4596-ab4b-8984f5afa70d', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-277' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-278: تمويل شركات انتظام (1 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تمويل شركات انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-278'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/3a8286ae-4880-430b-a569-b8848d5164ea', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-278' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/11LVSQDxOFx4RDgSO894Gsm1mrIDrsco7/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-278' AND ch."order" = 0 AND l."order" = 0
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');

-- ===== sky-279: مؤسسات ماليه انتظام (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مؤسسات ماليه انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-279'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الاولي بعد الميد', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/5da88543-f514-4268-97de-8f3c2852d026', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-279' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'كتاب ج2', NULL, 1, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-279' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/19x4Qh6T7eKkttjh5DmKuJ3VLOkC6zFJz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-279' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'كتاب ج2', 'link', '', 'external', 'https://drive.google.com/file/d/19x4Qh6T7eKkttjh5DmKuJ3VLOkC6zFJz/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-279' AND ch."order" = 0 AND l."order" = 1
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'كتاب ج2');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضره الثانيه', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/d4de1d89-b4e0-4776-96f5-cae1328a21ca', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-279' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المحاضرة الثالثه', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763584/1015e6c3-3047-4b2d-81fb-7b9e7be41102', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-279' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-280: سلوك مشتري سوبر انتظام (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'سلوك مشتري سوبر انتظام', NULL, 0, now()
FROM courses c WHERE c.slug='sky-280'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/edb05359-a77c-4047-a158-38514d05ed28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-280' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3cfeb9a0-7343-4770-a7d1-2e647d9f59db', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-280' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3b57c27a-8f69-4fdc-870f-a161637cc068', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-280' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-281: سلوم مشتري انتظام فاينال (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'سلوم مشتري انتظام فاينال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-281'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل الخامس', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/edb05359-a77c-4047-a158-38514d05ed28', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-281' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السادس', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3cfeb9a0-7343-4770-a7d1-2e647d9f59db', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-281' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'الفصل السابع', NULL, 2, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/763358/3b57c27a-8f69-4fdc-870f-a161637cc068', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-281' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);

-- ===== sky-282: تخلفات اللغه (3 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تخلفات اللغه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-282'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج1', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/504a443e-a793-494b-8b9d-76894d8f4788', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-282' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'مراجعه ج2', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/103a2e9f-a189-43a3-98d4-a12d65d3d82b', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-282' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملازم المراجعه', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-282' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه1', 'link', '', 'external', 'https://drive.google.com/file/d/1y5A0TQolNL_-45SYo3POjd7Oiqzqy0_R/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-282' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه1');
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه2', 'link', '', 'external', 'https://drive.google.com/file/d/1qm-FYa0x7RtjOTJskZ99YUOl4U_IJzcR/view?usp=sharing', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-282' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه2');

-- ===== sky-283: تخلفات اقتصاد اولي (4 lectures) =====
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'تخلفات اقتصاد اولي', NULL, 0, now()
FROM courses c WHERE c.slug='sky-283'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المراجعه الاولي', NULL, 0, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/38523bd2-2f58-4558-84db-7feffafb182a', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-283' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 0);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المراجعه ج2', NULL, 1, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/80f84d84-aabc-4c6d-8ca1-e1cbfc668b1c', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-283' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 1);
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'ملزمه', NULL, 2, 0, false, NULL, NULL, NULL, 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-283' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 2);
INSERT INTO attachments (id, lesson_id, name, kind, object_path, source, url, size_bytes, created_at)
SELECT gen_random_uuid(), l.id, 'ملزمه', 'link', '', 'external', 'https://drive.google.com/file/d/1utKS0S8_ElNK38__OkB_vd3-m9CU8d6G/view?usp=drivesdk', 0, now()
FROM lessons l JOIN chapters ch ON ch.id = l.chapter_id JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-283' AND ch."order" = 0 AND l."order" = 2
AND NOT EXISTS (SELECT 1 FROM attachments a WHERE a.lesson_id = l.id AND a.name = 'ملزمه');
INSERT INTO lessons (id, chapter_id, title, description, "order", duration_seconds, is_preview, video_object_path, video_source, video_url, status, created_at)
SELECT gen_random_uuid(), ch.id, 'المراجعه الأخيرة', NULL, 3, 0, false, NULL, 'bunny', 'https://player.mediadelivery.net/play/765106/7d0fc2c9-258e-47c0-b15c-3e402691c680', 'active', now()
FROM chapters ch JOIN courses c ON c.id = ch.course_id
WHERE c.slug='sky-283' AND ch."order" = 0
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id = ch.id AND l."order" = 3);

-- ===== sky-284: مراجعة اصول محاسبه 1 (0 lectures) =====
-- NOTE sky-284: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة اصول محاسبه 1', NULL, 0, now()
FROM courses c WHERE c.slug='sky-284'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-285: مراجعة مبادئ اقتصاد (0 lectures) =====
-- NOTE sky-285: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة مبادئ اقتصاد', NULL, 0, now()
FROM courses c WHERE c.slug='sky-285'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-286: مراجعة رياضيات الاعمال (0 lectures) =====
-- NOTE sky-286: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة رياضيات الاعمال', NULL, 0, now()
FROM courses c WHERE c.slug='sky-286'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-287: مراجعة مبادئ القانون (0 lectures) =====
-- NOTE sky-287: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة مبادئ القانون', NULL, 0, now()
FROM courses c WHERE c.slug='sky-287'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-288: مراجعة اصول الاداره (0 lectures) =====
-- NOTE sky-288: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة اصول الاداره', NULL, 0, now()
FROM courses c WHERE c.slug='sky-288'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-289: مراجعة دراسه بلغه (0 lectures) =====
-- NOTE sky-289: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة دراسه بلغه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-289'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);

-- ===== sky-290: مراجعة علم سياسه (0 lectures) =====
-- NOTE sky-290: Sky returns 0 lectures for this course (verified live); chapter only, no lessons.
INSERT INTO chapters (id, course_id, title, description, "order", created_at)
SELECT gen_random_uuid(), c.id, 'مراجعة علم سياسه', NULL, 0, now()
FROM courses c WHERE c.slug='sky-290'
AND NOT EXISTS (SELECT 1 FROM chapters ch WHERE ch.course_id = c.id AND ch."order" = 0);
