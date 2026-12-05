# Retool AI Chat — Instructions (read this first)

## Step 0 — Read the README first
Before you do anything else, read the full README in this public repo:
https://github.com/nealonmask-stack/sheshkabab-sky-sync/blob/main/README.md

That README is the single source of truth for this project. It explains:
- SheshKabab (site, admin, Heroku API, Supabase, Retool)
- Sky JesoorLMS (Laravel + Inertia, no login needed)
- The exact DB schema for courses / chapters / lessons / attachments
- The sync rules (key by Sky ID, slug sky-{id}, never DELETE, archive = status='archived', no prices)
- The 2026-12-04 results (156 live Sky courses, 990 lessons, 797 Bunny videos, 310 Drive attachments)
- How to detect new courses/videos and how to add them

Do not guess anything the README already answers. If the README and your assumption disagree, the README wins.

## Step 1 — Get access to the code
You will be given a GitHub access token by the owner. Use it to access the private repo:
https://github.com/ispottu-tech/SheshaKabab

Do not share, print, or store the token anywhere. Do not commit it. Do not put it in any file, README, or SQL.

## Step 2 — The task
The 156 published Sky courses (kind='sky', slug sky-{id}) are live in the database and show in the admin, but they do NOT show on the public site https://sheshkabab.tech/browse under the default filter.

Why (verified 2026-12-05):
- /browse defaults to Type "مناهج الكلية" + Year "الفرقة الثانية" and shows only 12 EduLens courses.
- Type "مناهج الكلية" with all years shows 22 courses, all non-Sky. Type "كورسات جانبية" shows 5, all non-Sky. 22 + 5 = 27 = the EduLens total.
- Sky courses appear only under Type "الكل" (183 total with all years).
- Direct pages work: https://sheshkabab.tech/courses/sky-133 and /sky-135 load with lessons.
- Public search is also broken for Arabic: "تكاليف" / "تمويل" / "احمد" return 0 results, even with all filters on "الكل". Admin search works.

Fix, in order:
1. Make kind='sky' courses appear under "مناهج الكلية" in the public browse filter, without changing the database kind values and without touching EduLens courses.
2. Fix the public search so Arabic queries (title, instructor name) return results.
3. Do not change prices, do not delete anything, do not archive anything, do not change the 156 Sky courses' slugs, titles, years, or lessons.

## Step 3 — Report back
When done, report:
- The exact files and lines you changed
- How you verified it (browse default filter count, search "تكاليف" count)
- Anything you did NOT change and why
