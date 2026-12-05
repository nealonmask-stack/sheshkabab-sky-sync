# Retool Chat — Study the project FIRST, then diagnose. Do not deploy blind.

Read this file fully before touching any code. The project has become messy because fixes were deployed without understanding the codebase first. That stops now.

## Step 0 — Study (mandatory, before any change)

1. Read `README.md` in this repo (sheshkabab-sky-sync) fully. It documents the Sky sync, the SheshKabab database schema (courses, chapters, lessons, attachments), the slug scheme (`sky-{id}`), and the known facts.
2. In the SheshaKabab app repo (ispottu-tech/SheshaKabab, which you are connected to), map the code first:
   - Where is the public browse page (`/browse`)? Which component/fetch loads the course list?
   - Where are the Type filter ("مناهج الكلية" / "كورس جانبي" / "الكل") and the Year filter (1–4) defined? What are their default values?
   - How is a course's "type" decided — from which database column/value? What type value do Sky courses have (they were imported with kind='sky')?
   - Where is the public Arabic search implemented? Why does searching "تكاليف" return 0 on the public site while the admin search returns 7?
   - What does the admin dashboard show vs the public site for the same query?
3. Write a short summary of what you found (files + line references) BEFORE proposing any fix. If something is unclear, ask the user — do not guess.

## Step 1 — Diagnose the current regression (no code changes yet)

Verified facts (2026-12-05 morning, Cairo):
- `/browse` now shows only 5 courses, all "كورس جانبي" from EduLens.
- The Type and Year filters have DISAPPEARED from the page entirely. Yesterday (2026-12-04 ~00:51 Cairo) the page defaulted to "مناهج الكلية" + Year 2 with 12 courses, and switching Type to "الكل" showed all 183.
- Sky courses are still invisible in browse. Public search for "تكاليف" still returns 0.
- The data is intact: direct pages `/courses/sky-133` (13 lessons) and `/courses/sky-135` (17 lessons) load fine. This is a browse/discoverability bug, not data loss.
- What changed the page is UNKNOWN. Check git history and the last deploys first: what commits/deployments touched the browse page or its filters since 2026-12-04 00:51 Cairo? Was it you? Report exactly what you find, with commit hashes.

## Step 2 — Propose, do not deploy

- Propose the fix in writing (which files, what change, why) and WAIT for the user to approve it before changing or deploying anything.
- The previously approved direction was: classify Sky as "مناهج الكلية" in CODE (not by editing the database), so Sky appears in the default view alongside EduLens — OR make the default Type "الكل". Do not change the database course types.
- Never DELETE or archive courses as part of this fix. Archiving is `status='archived'` only, and only for courses confirmed gone from the source — never archive everything.
- Prices: the user does NOT want prices shown (price_cents is 0 by his rule). Do not add prices.

## Rules

- Never ask for, paste, or print any password, token, or secret in chat. The access token you were given stays in your own connection.
- Never deploy, commit, or change production code without the user approving the exact change first.
- If you cannot find something, say so and ask — do not invent a file, a column, or a value.
- Work in English in the repo, but explain your summary to the user in simple Egyptian Arabic.
